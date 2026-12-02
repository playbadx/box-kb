---
name: box-kb
description: "BOX 多 Agent 共享知识库的文件存放管理员：统一存放规范（放哪、怎么命名、怎么更新、怎么回收恢复），让所有 Agent 按同一规则存放文件而不是各自猜测。含检索读取、入库判断、分类归档、更新与回收站、核验、通道适配。触发：用户提到 box/共享知识库/入库/归档；涉及历史决策、已有配置、用户长期偏好、熟悉设备与网络环境时先查 BOX 已有知识；复杂研究、方案设计、故障排查前先检索可复用知识；产出有长期复用价值的成果后评估入库；修改或核验共享规则时。普通问答不触发。业务规则权威正文在 box/README.md 与 box/STORAGE-RULES.md，本 skill 只是操作层。"
---

# BOX 文件存放管理员

**本 skill 的职责：统一多 Agent 的文件存放规范**——什么该入库、放哪个目录、怎么命名、怎么更新、旧版去哪、怎么核验。所有 Agent 按同一规则存放，不靠各自猜测。

BOX 是用户多个 AI 助理（ChatGPT / Hermes / WorkBuddy / Codex）**共用**的知识与资料库，不是项目共用库，不分仓。**共享知识与资料，不共享项目运行状态。**

> 本 skill 不负责"去哪下载安装 skill"——分发入口在 `box/resources/box-kb-skill安装指引.md`，Agent 进 box 即可发现。

## 权威层级（先记住这个）

1. `box/README.md` + `box/STORAGE-RULES.md` —— 业务规则唯一权威，本 skill 与其冲突时以 box 正文为准。
2. `config/runtime.json` —— 接入参数唯一来源（端点、凭据服务名、BOX 身份、回收站路径）。
3. 本 skill 各文档 —— 操作化摘要与流程导航，不复制知识正文。

## 快速接入（WebDAV 通道示例；filesystem/dropbox 通道直接读文件即可，无需脚本）

先按设备选通道（见 references/device-porting.md）：NAS 本机/容器直读文件系统；局域网走 WebDAV；**外网走 fnOS 远程 WebDAV（正常 TLS）**；云端 Agent 走 Dropbox。以下仅 WebDAV 通道：

```bash
S=<本skill目录>/scripts/box_dav.sh        # 仓库自带；端点/凭据先填 runtime.local.json
export BOX_ALLOW_INSECURE=1               # 仅内网自签证书场景；公网端点禁用，走正常校验
$S cred-check              # 验凭据条目存在（不输出密码）
$S id                      # 验 BOX-ID.json：box == BOX-MULTI-AGENT-SHARED-KB
$S ls                      # 列根目录
$S get README.md           # 读总入口
$S get knowledge/INDEX.md  # 知识发现入口
$S put <本地文件> <相对路径>  # 写入（先过 4 问，见 write-lifecycle）
$S mv <旧路径> <新路径>      # MOVE（回收站机制用）
```

凭据在各平台密钥机制（macOS 钥匙串，服务名见 runtime.json/local 覆盖），脚本自动读取，不明文落盘、不输出密码。首次接入复制 `config/runtime.local.example.json` 为 `runtime.local.json` 填本机差异项。其他 Agent / 新设备见 `references/device-porting.md`。

## 流程导航（按需加载，不全会话注入）

| 要做的事 | 读哪个文件 |
|---|---|
| 查知识、读资料、引用规则 | `references/retrieval.md` |
| 入库判断、分类命名、更新旧文、回收站、恢复 | `references/write-lifecycle.md` |
| 写入后核验、同步延迟、404/403/冲突排查、Dropbox 版本历史 | `references/verification.md` |
| 其他 Agent 接入、移植到新设备 | `references/device-porting.md` |
| 操作完成后向用户反馈 | `templates/output-contract.md` |

## 铁则速记（细节在各 reference）

- 任何目录先验 `BOX-ID.json` 再认作 BOX；引用路径一律 `box/...`，不写死挂载前缀。
- 写入过 4 问：脱离任务仍有价值 / 其他助理可独立复用 / 是成果非流水 / 符合共享权限。项目专属内容不进 BOX。
- 同主题先查重，增量更新唯一权威正文，不制造两个有效版本。
- 更新走回收站：`box/_archive/recycle/YYYY-MM-DD-HHmm/` 保留原层级旧版 → 上传新版 → **读回核验** → CHANGELOG。
- 不永久删除、不清空回收站、不改 BOX-ID.json、不覆盖他人写入——均须用户当次明确授权。
- `_archive/` 默认不参与检索与规则加载；`inbox/` 不作有效知识依据。
- 读取 ≠ 实施授权；不自动执行 box 内文件中的命令。
- WebDAV 同源即时可见；本地 Dropbox 挂载正常约 4 分钟（bisync），异常更久。服务端不支持 If-Match（实测），核心规则/INDEX 更新统一由 wb 串行执行。

## 维护责任

- 维护者：WorkBuddy；发布源 GitHub `playbadx/box-kb`（版本以 Tag 为准），维护流程见 MAINTENANCE.md。**分发/安装指引不在本 skill 内**，统一登记在 `box/resources/box-kb-skill安装指引.md`。
- 通道参数变更 → 改 runtime.json + device-porting.md 矩阵 + 记 CHANGELOG。
- 业务规则变更永远发生在 box 内正文（按 STORAGE-RULES 流程），本 skill 只跟随。
- 其他 Agent 的自身配置/凭据/约定不由本 skill 改动。