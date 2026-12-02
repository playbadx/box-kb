# 不同 Agent 接入与移植适配

> 原则：BOX 的业务规则对所有 Agent 完全一致（box/README.md + STORAGE-RULES.md，不分仓）；**差异只在传输通道**。本文件维护各 Agent 的通道适配，不维护业务规则。

## 统一不变量（任何 Agent 接入都必须遵守）

1. 先验 `BOX-ID.json` 的 `box == BOX-MULTI-AGENT-SHARED-KB`，再读 README。
2. 引用路径一律 `box/...`，不写死挂载前缀。
3. 写入过 4 问；更新走回收站机制；`_archive/` 默认排除。
4. 凭据不落明文；各 Agent 用各自平台的密钥机制存 WebDAV 凭据。

## 各 Agent 通道矩阵

| Agent | 运行位置 | 首选通道 | 备选 | 凭据存放 |
|---|---|---|---|---|
| **WorkBuddy** | iMac (macOS) | WebDAV 5006 + `automation/box_dav.sh` | 本地 Dropbox 挂载（只读优先） | macOS 钥匙串 `box-webdav-gmk-5006` |
| **Hermes** | GMK 容器 | 文件系统直读 `/vol2/@team/work/box`（零延迟） | WebDAV 5006（容器内 curl） | 容器 .env（Hermes 自己的约定，wb 不改） |
| **Codex** | Mac / 服务器 | WebDAV 5006（同一凭据）或 NAS SSH 执行 | 本地 Dropbox 挂载 | 各自平台密钥机制 |
| **ChatGPT** | 云端 | Dropbox 官方连接器（只能看到共享的 box/） | 无 | Dropbox OAuth（小号） |

- WebDAV 端点与凭据服务名见 `config/runtime.json`（单一参数源）。
- ChatGPT 走 Dropbox 链路，写入经 bisync 回流，**最坏 4 分钟延迟**；其他 Agent 读 ChatGPT 刚写的内容时注意时效。
- Dropbox 官方远程 MCP 仅对预登记客户端开放（Claude Code/Cursor/Codex 等），WorkBuddy 不可用。

## 移植到新设备 / 新 Agent 的步骤

1. 复制本 skill 目录到目标平台的 skills 目录（wb 用户级为 `~/.workbuddy/skills/`）。
2. 复制 `config/runtime.local.example.json` 为 `config/runtime.local.json`（已被 .gitignore 忽略，**不提交**），只写本机差异项（凭据服务名、本地挂载路径）。**不要改被 git 跟踪的 runtime.json**——那会导致 pull 冲突。加载优先级 local > public；BOX 身份与安全规则不可被本地覆盖。
3. 在目标平台密钥机制中存入 WebDAV 凭据（user=agent；密码向用户索取，不写入任何文件）。
4. 验证：`id` 核验 BOX-ID → `ls` 根目录 → `get README.md` 读回。三步通过即接入完成。
5. 无 helper 脚本的平台：按 runtime.json 参数用 curl 直接 PROPFIND/GET/PUT（注意中文路径 URL 编码）。

## TLS 策略（scripts/box_dav.sh 已实现，不静默降级）

| 配置 | 行为 |
|---|---|
| `BOX_CA_CERT=<ca.pem>` | 用指定 CA 校验（推荐，一次配置长期有效） |
| `BOX_ALLOW_INSECURE=1` | 显式允许 -k，**脚本校验端点必须是内网 IP**（192.168/10/172.16-31），公网端点直接拒绝 |
| 都未配置 | 正常 TLS 校验；自签证书失败则**报错退出**（rc=90），提示配置方法，不自动降级 |

wb 当前用 `BOX_ALLOW_INSECURE=1`（内网 192.168.20.176）；有条件时换 BOX_CA_CERT 更稳妥。

## 维护边界

- 本 skill 由 WorkBuddy 维护（用户 2026-12-02 指定），**写全所有 Agent 的对接方式**；但其他 Agent 自身的配置文件/凭据/约定不由 wb 改动。
- 通道参数变更（端口/路径）时：改公共 runtime.json → 同步本文件矩阵 → 记 CHANGELOG；设备专属值只进各自 runtime.local.json。
- 业务规则变更永远发生在 box 内正文，由有权 Agent 按 STORAGE-RULES 更新，本 skill 只跟随不复制。