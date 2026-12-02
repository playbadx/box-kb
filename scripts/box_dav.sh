#!/bin/bash
# box-kb 公共 WebDAV 客户端（BOX 共享知识库）
# 参数来源优先级：环境变量 > config/runtime.local.json > config/runtime.json
# 凭据：macOS 钥匙串（服务名/账号来自配置），绝不落明文、绝不输出密码
#
# 用法:
#   box_dav.sh ls [子路径]              # 列目录（解码中文路径）
#   box_dav.sh get <远程路径> [本地]     # 下载；省略本地则输出 stdout
#   box_dav.sh put <本地文件> <远程路径> # 上传（普通覆盖，见下方并发说明）
#   box_dav.sh mkdir <远程路径>
#   box_dav.sh mv <远程旧路径> <远程新路径>  # MOVE，目标存在则失败（Overwrite: F）
#   box_dav.sh del <远程路径>            # 直接删除；按 BOX 规则应先移旧版入 _archive/recycle/
#   box_dav.sh id                       # 验 BOX-ID.json 身份
#   box_dav.sh cred-check               # 只验证凭据条目存在，不输出密码
#
# TLS 策略（不静默降级）:
#   BOX_CA_CERT=<ca.pem>       用指定 CA 校验（推荐）
#   BOX_ALLOW_INSECURE=1       显式允许 -k，仅限内网端点（192.168.* / 10.* / 172.16-31.*）
#   两者都未配置且证书校验失败 → 报错退出，提示配置方法
#
# 并发说明（2026-12-02 实测）:
#   飞牛 WebDAV 忽略 If-Match 头（伪造 ETag 仍 201 覆盖），条件写入不可用。
#   本脚本不提供条件写入；核心规则/INDEX 等关联更新统一由 WorkBuddy 串行执行，
#   其他 Agent 写前读最新原件、写后读回核验，冲突即停。
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CFG_PUB="$SKILL_DIR/config/runtime.json"
CFG_LOCAL="$SKILL_DIR/config/runtime.local.json"

cfg() { # cfg <jq式点路径> —— local 覆盖 public
  python3 - "$1" "$CFG_LOCAL" "$CFG_PUB" <<'PYEOF'
import json,sys,os
key=sys.argv[1].split('.')
for p in sys.argv[2:]:
    if not os.path.exists(p): continue
    try: d=json.load(open(p))
    except Exception: continue
    cur=d; ok=True
    for k in key:
        if isinstance(cur,dict) and k in cur: cur=cur[k]
        else: ok=False; break
    if ok and cur is not None:
        print(cur); sys.exit(0)
sys.exit(1)
PYEOF
}

# 本脚本仅服务 WebDAV 通道（局域网或 fnOS 远程均可）；文件系统/Dropbox 通道无需本脚本。
# 端点/账号无公共默认：必须由 runtime.local.json 或环境变量提供（通用性：不绑定任何一台设备）。
BASE="${BOX_BASE_URL:-$(cfg access.webdav.base_url || true)}"
USER="${BOX_USER:-$(cfg access.webdav.user || true)}"
KC_SERVICE="${BOX_KC_SERVICE:-$(cfg access.webdav.keychain_service || true)}"
KC_ACCOUNT="${BOX_KC_ACCOUNT:-$(cfg access.webdav.keychain_account || true)}"
if [ -z "$BASE" ] || [ -z "$KC_SERVICE" ]; then
  echo "未配置 WebDAV 通道：复制 config/runtime.local.example.json 为 config/runtime.local.json 填写 base_url/凭据服务名，或用 BOX_BASE_URL/BOX_KC_SERVICE 环境变量。文件系统/Dropbox 通道无需本脚本。" >&2
  exit 1
fi
[ -n "$USER" ] || USER=agent
[ -n "$KC_ACCOUNT" ] || KC_ACCOUNT="$USER"

# --- TLS 策略 ---
TLS_ARGS=()
if [ -n "${BOX_CA_CERT:-}" ]; then
  [ -f "$BOX_CA_CERT" ] || { echo "BOX_CA_CERT 文件不存在: $BOX_CA_CERT" >&2; exit 1; }
  TLS_ARGS=(--cacert "$BOX_CA_CERT")
elif [ "${BOX_ALLOW_INSECURE:-0}" = "1" ]; then
  HOST=$(python3 -c 'import sys,urllib.parse;print(urllib.parse.urlparse(sys.argv[1]).hostname or "")' "$BASE")
  case "$HOST" in
    192.168.*|10.*|172.16.*|172.17.*|172.18.*|172.19.*|172.2[0-9].*|172.3[01].*) TLS_ARGS=(-k) ;;
    *) echo "BOX_ALLOW_INSECURE 仅限内网端点，拒绝用于: $HOST" >&2; exit 1 ;;
  esac
fi

curl_dav() { # 统一入口：证书失败不静默降级
  local out rc
  out=$(curl -s ${TLS_ARGS[@]+"${TLS_ARGS[@]}"} -u "$USER:$PASS" "$@" 2>&1) && rc=0 || rc=$?
  if [ $rc -eq 60 ]; then
    printf '%s\n' "TLS 证书校验失败（自签证书）。请配置 BOX_CA_CERT=<ca.pem>，或内网端点显式 BOX_ALLOW_INSECURE=1。不自动降级。" >&2
    return 90
  fi
  [ $rc -ne 0 ] && { echo "curl 失败 rc=$rc: $out" >&2; exit $rc; }
  printf '%s' "$out"
}

enc() { python3 -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$1"; }
url() { echo "${BASE}/$(enc "${1:-}")"; }

case "${1:-}" in
  cred-check)
    if security find-generic-password -s "$KC_SERVICE" -a "$KC_ACCOUNT" >/dev/null 2>&1; then
      echo "凭据条目存在: service=$KC_SERVICE account=$KC_ACCOUNT"
    else
      echo "凭据条目不存在: service=$KC_SERVICE account=$KC_ACCOUNT" >&2; exit 1
    fi
    exit 0 ;;
esac

# 其余命令需要密码：读入变量，不回显、不进 argv 之外的任何输出
PASS=$(security find-generic-password -s "$KC_SERVICE" -a "$KC_ACCOUNT" -w 2>/dev/null) \
  || { echo "钥匙串读取失败，先运行 cred-check 排查" >&2; exit 1; }

case "${1:-}" in
  ls)
    shift; P="${1:-}"
    curl_dav -X PROPFIND -H "Depth: 1" "$(url "$P")" | python3 -c '
import sys,re,urllib.parse
s=sys.stdin.read()
self_path=sys.argv[1].strip("/")
base=urllib.parse.urlparse(sys.argv[2]).path.strip("/")
for h,b in re.findall(r"<D:href>([^<]+)</D:href>(.*?)</D:response>",s,re.S):
    p=urllib.parse.unquote(h).strip("/")
    if p==base+("/"+self_path if self_path else ""): continue
    name=p.split("/")[-1]
    kind="DIR " if h.endswith("/") else "FILE"
    m=re.search(r"<D:getcontentlength>(\d+)",b)
    print(f"{kind} {name:50s} {int(m.group(1)) if m else 0:>10d}")
' "$P" "$BASE"
    ;;
  get)
    shift; R="$1"; L="${2:--}"
    if [ "$L" = "-" ]; then curl_dav "$(url "$R")"
    else curl -s ${TLS_ARGS[@]+"${TLS_ARGS[@]}"} -u "$USER:$PASS" -o "$L" "$(url "$R")" -w "GET %{http_code} %{size_download}B\n"; fi
    ;;
  put)
    shift; L="$1"; R="$2"
    [ -f "$L" ] || { echo "本地文件不存在: $L" >&2; exit 1; }
    curl -s ${TLS_ARGS[@]+"${TLS_ARGS[@]}"} -u "$USER:$PASS" -T "$L" "$(url "$R")" -w "PUT %{http_code} %{size_upload}B\n"
    ;;
  mkdir)
    shift
    curl -s ${TLS_ARGS[@]+"${TLS_ARGS[@]}"} -u "$USER:$PASS" -X MKCOL "$(url "$1")" -w "MKCOL %{http_code}\n"
    ;;
  mv)
    shift
    curl -s ${TLS_ARGS[@]+"${TLS_ARGS[@]}"} -u "$USER:$PASS" -X MOVE -H "Destination: $(url "$2")" -H "Overwrite: F" "$(url "$1")" -w "MOVE %{http_code}\n"
    ;;
  del)
    shift
    curl -s ${TLS_ARGS[@]+"${TLS_ARGS[@]}"} -u "$USER:$PASS" -X DELETE "$(url "$1")" -w "DELETE %{http_code}\n"
    ;;
  id)
    BODY=$(curl_dav "$(url BOX-ID.json)") || exit $?
    printf '%s' "$BODY" | python3 -c 'import sys,json;d=json.load(sys.stdin);print("box =",d.get("box"),"| version =",d.get("box_version"))'
    ;;
  *)
    sed -n '2,26p' "$0"; exit 1
    ;;
esac