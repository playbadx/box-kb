# 不同 Agent 接入与移植适配

> 原则：BOX 的业务规则对所有 Agent 完全一致（box/README.md + STORAGE-RULES.md，不分仓）；**差异只在传输通道**。本文件维护各 Agent 的通道适配，不维护业务规则。

## 统一不变量（任何 Agent 接入都必须遵守）

1. 先验 `BOX-ID.json` 的 `box == BOX-MULTI-AGENT-SHARED-KB`，再读 README。
2. 引用路径一律 `box/...`，不写死挂载前缀。
3. 写入过 4 问；更新原位覆盖；`box-old/`（历史档案）默认排除，且**不再新增任何内容**。
4. 凭据不落明文；各 Agent 用各自平台的密钥机制存 WebDAV 凭据。

## 各 Agent 通道矩阵

**通道按设备环境自选，不绑定任何 Agent。** 四种通道类型（runtime.json `channel_types`）：

| 通道类型 | 适用场景 | 示例 | 时效 |
|---|---|---|---|
| `filesystem` | Agent 所在环境已直挂 BOX | 直读 **Agent 自身接入配置规定的 BOX 目录**（各环境挂载名不同，先验 `BOX-ID.json`；引用一律 `box/...`） | 同源即时 |
| `webdav_lan` | 局域网内设备 | wb → 局域网 WebDAV（端点见各自 runtime.local.json）+ scripts/box_dav.sh | 同源即时 |
| `webdav_remote` | **外网设备** | fnOS 自带远程访问 WebDAV，或其他安全隧道 | 同源即时（同一 NAS） |
| `dropbox` | 云端 Agent / 无 NAS 直连 | ChatGPT Dropbox 连接器；本地 Dropbox 挂载 | bisync 正常约 4 分钟 |

当前各 Agent 实际选择（示例，非强制）：wb=webdav_lan（备选本地 Dropbox 只读）；Hermes=filesystem；Codex=按所在设备选 webdav_lan/remote 或 filesystem；ChatGPT=dropbox。凭据一律存各自平台密钥机制（macOS 钥匙串 / 容器 .env / OAuth），不落明文。

**外网通道注意**：fnOS 远程 WebDAV 走公网域名，**必须正常 TLS 校验**（fnOS 远程访问有正式证书）；`BOX_ALLOW_INSECURE` 仅限内网 IP，脚本会拒绝公网端点。远程端点地址/端口以用户当次提供为准，不写死在本 skill。

- 通道类型与示例见 `config/runtime.json`；**实际端点/凭据/路径写各自 `runtime.local.json`**（公共配置不含任何设备专属值）。
- ChatGPT 走 Dropbox 链路，写入经 bisync 回流，**正常约 4 分钟，异常时可能更久**；其他 Agent 读 ChatGPT 刚写的内容时注意时效。
- Dropbox 官方远程 MCP 仅对预登记客户端开放（Claude Code/Cursor/Codex 等），workbuddy 不可用。

## 新设备 / 新 Agent 接入步骤（装好本 skill 之后）

> 下载安装方式见 `box/box-kb-skill安装指引.md`（分发入口在 box，不在本 skill）。以下只讲接入配置。

1. **选通道**：按设备环境四选一（filesystem / webdav_lan / webdav_remote / dropbox）。文件系统与 Dropbox 通道**无需任何脚本**，直接读写即可。
2. WebDAV 通道：复制 `config/runtime.local.example.json` 为 `config/runtime.local.json`（.gitignore 已忽略，**不提交**），填 base_url、账号、凭据服务名。**不要改被 git 跟踪的 runtime.json**。加载优先级 local > public；BOX 身份与安全规则不可被本地覆盖。
3. 在目标平台密钥机制中存入凭据（账号/密码向用户索取，不写入任何文件）。
4. 验证（任何通道同样三步）：读 `BOX-ID.json` 核验身份 → 列根目录 → 读回 `README.md`。WebDAV 通道可用 `scripts/box_dav.sh id/ls/get`；其他通道用各自原生文件工具。
5. 无 bash 的平台：按 local 配置用任意 HTTP 客户端 PROPFIND/GET/PUT（注意中文路径 URL 编码）；或直接用 filesystem/dropbox 通道。

## WebDAV 通道工具用法（scripts/box_dav.sh，可选）

```bash
S=<本skill目录>/scripts/box_dav.sh   # 端点/凭据先填 runtime.local.json
export BOX_ALLOW_INSECURE=1          # 仅内网自签证书；公网端点禁用
$S cred-check   # 验凭据存在（不输出密码）
$S id           # 强制身份校验（不匹配即拒绝）
$S ls / get <路径> / put <本地> <路径> / mkdir / mv <旧> <新>
# del 须 BOX_ALLOW_DELETE=1（当次授权）
# 受保护：BOX-ID.json / README.md / STORAGE-RULES.md / CHANGELOG.md / knowledge/INDEX.md，以及 box-old/ 全部路径
#         → 须 BOX_ALLOW_PROTECTED=1 才能写；普通写入、mv 目标、删除均拦截
```

**账号角色**：`apps` 是默认维护账号（BOX 文件属主，SSH/本地直读用它）；`agent` 是 WebDAV 备用通道，对 `700 apps:Users` 的文件无读权限，`id` 会报 404。**备用通道权限不足不构成阻塞**，切 apps 通道即可，详见 verification.md。

安全边界（脚本内置）：HTTP 状态码校验（失败即停，MOVE 失败不继续替换）；写入前强制 BOX 身份校验（`put`/`mkdir`/`mv`/`del` 均校验）；路径禁越界/绝对/URL；端点强制 HTTPS；insecure 仅限内网 IP（ipaddress 判定）；受保护文件与 `box-old/` 写保护。

**脚本只做传输与安全边界，不做分类判断**：目录层级、板块词表、同义目录、命名合规、内容查重等由 Agent 按 write-lifecycle.md 的写前检查执行。**BOX 是存放区不是运行环境**：BOX 只存放资料，本 skill 只提供操作指引，实际操作优先用 Agent 自身原生工具；`scripts/box_dav.sh` 是**可选**的 WebDAV 辅助，不作为强制运行依赖，不在其上扩展分类、校验、测试或自动维护能力。

## TLS 策略（scripts/box_dav.sh 已实现，不静默降级）

| 配置 | 行为 |
|---|---|
| `BOX_CA_CERT=<ca.pem>` | 用指定 CA 校验（推荐，一次配置长期有效） |
| `BOX_ALLOW_INSECURE=1` | 显式允许 -k，**脚本校验端点必须是内网 IP**（192.168/10/172.16-31），公网端点直接拒绝 |
| 都未配置 | 正常 TLS 校验；自签证书失败则**报错退出**（rc=90），提示配置方法，不自动降级 |

自签证书仅出现在内网直连场景；fnOS 远程访问等公网端点有正式证书，走正常校验即可。

## 维护边界

- 本 skill 由 workbuddy 维护（用户 2026-12-02 指定），**写全所有 Agent 的对接方式**；但其他 Agent 自身的配置文件/凭据/约定不由 wb 改动。
- 通道参数变更（端口/路径）时：改公共 runtime.json → 同步本文件矩阵 → 记 CHANGELOG；设备专属值只进各自 runtime.local.json。
- 业务规则变更永远发生在 box 内正文，由有权 Agent 按 STORAGE-RULES 更新，本 skill 只跟随不复制。