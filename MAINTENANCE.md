# MAINTENANCE — box-kb 维护与发布机制

## 责任

- **维护者**：workbuddy（用户 2026-12-02 指定："让你维护就写全，不只写 wb 对接"）。
- **维护范围**：本 skill 全部文件，含所有 Agent 的通道适配矩阵（device-porting.md）。
- **不维护**：box 内业务规则正文（由有权 Agent 按 STORAGE-RULES 更新）；其他 Agent 自身的配置、凭据、约定。

## 发布源与安装源（2026-12-02 用户定）

- **唯一发布源：GitHub `playbadx/box-kb`（public，2026-12-05 用户授权转公开）**，https://github.com/playbadx/box-kb 。版本以 GitHub 为准，发布打 tag（vX.Y.Z）。
- **本地维护源**：维护者（wb）自身环境的用户级 skills 目录中的 box-kb（已 git 化并 track origin/main；具体路径属维护者环境，不写入本公共 skill）。wb 负责在此修改、自检、commit、push、打 tag。
- **其他 Agent 安装/升级**：唯一说明入口在 `box/box-kb-skill安装指引.md`（本 skill 不重复维护安装教程）。版本口径：main = wb 维护工作面；**Tag = 正式发布**；安装副本只 checkout Tag，未打 tag 的提交不视为发布。
- 副本方不承担维护；发现问题的反馈路径是提 issue 或告知用户，由 wb 在维护源修改后发布。

## 升级触发与流程

| 触发 | 动作 |
|---|---|
| WebDAV 端口/路径/凭据服务名变更 | 改 `config/runtime.json` → 同步 device-porting.md 矩阵 → CHANGELOG |
| box 版本升级（BOX-ID.json box_version 变化） | 重读 README/STORAGE-RULES → 核对各 reference 摘要是否过时 → 更新 runtime.json `box_version_seen` → CHANGELOG |
| 新 Agent 接入 | device-porting.md 增加通道行（只写通道，不写业务规则）→ CHANGELOG |
| 实操踩坑 | 补进对应 reference 的排查表 → CHANGELOG |

每次升级：版本号递增（语义化：参数/文案 patch，流程变化 minor，结构变化 major）→ 更新 runtime.json `skill_version` 与 `updated` → 记 CHANGELOG → 一致性自检 → commit + push origin main → 打 tag vX.Y.Z 并推送。**未推送 GitHub 的本地改动不算发布。**

## 发布前验收（涉及脚本/流程变更的版本必做；纯文案可只做静态项）

静态：
1. runtime.json / example 可解析（`python3 -m json.tool`）。
2. SKILL.md frontmatter 完整；导航表与实际文件一一对应。
3. `git status` 确认 runtime.local.json 未被跟踪；`git ls-files | grep local.json` 只应出现 example。
4. 凭据扫描：`git diff --cached | grep -iE "(password|token|secret|weir_live|BEGIN.*PRIVATE)"` 无命中（服务名/账号名不算凭据）。
5. 历史提交抽查：`git log -p | grep -iE "weir_live_|ghp_|gho_|BEGIN.*PRIVATE"` 无明文凭据。

实操（真实环境，静态不能替代）：
6. `cred-check` 不输出密码；`id` 身份匹配（**用 apps 通道验证**；agent 备用通道报 404 属预期限制，不算失败）。
7. 临时文件 put→get diff 一致→del 清理（在 resources/ 等可写目录）。
8. `mkdir` 与 `mv` 目标均执行身份校验与受保护检查；写 `box-old/` 被拒绝；`mv` 目标受保护时被拒绝。
9. TLS 无配置时报错不降级、公网端点拒绝 insecure。
10. 条件写入行为与文档结论一致（服务端忽略 If-Match，不得声称原子）。
11. 从 GitHub 按 tag 全新 clone 到临时目录，脚本可跑通 id/ls/get（验证仓库自足性）。

## 验收测试层级（手工执行，不落脚本）

> 2026-12-04 用户明确：**BOX 是存放区，不是运行环境；skill 用指引替代脚本**。脚本多处运行会版本漂移、结果不一致。因此测试写成**可照做的步骤与判定标准**，不生成测试脚本、不在 BOX 内执行。复跑时按表逐条手工做，记录实际结果。

| 层级 | 验证目标 | 判定方式 |
|---|---|---|
| L1 规则 | 文档里有对应规则 | 能指出具体条款（STORAGE-RULES 章节 / write-lifecycle 小节） |
| L2 分类 | 相同输入得到相同目标路径 | 按三步法走一遍，路径与映射表一致 |
| L3 执行 | 非法操作**真的**被挡住 | 实际发起操作被拒，不是只写在文档里 |
| L4 发布 | 从正式 Tag 全新安装可用 | clone → 配置 → `id`/`ls`/`get` 通过 |
| L5 一致性 | BOX 与 skill 版本、口径一致 | `BOX-ID.json` 的 `box_version` = `runtime.box_version_seen`；词表与路径示例一致 |

### L2 分类用例（期望目标路径）

| 输入 | 期望结果 |
|---|---|
| 新发现一个 SOL KOL 钱包地址 | 定位 `resources/crypto/wallet/` 现有地址库，去重后原位追加，不新建库 |
| 新增 EVM 聪明钱包地址库 | 复用 `resources/crypto/wallet/`，不另建 `wallets/`、`wallet_address/` |
| 一份 Meme 研究报告 | `research/market/crypto/meme/YYYY-MM-DD-主题.md` |
| 一份 NAS 备份方案 | `knowledge/tech/主题-方案.md` |
| 一张设计原始参考图 | `resources/design/`，保原件原名 |
| 一份已确认的设计规范 | `knowledge/design/design.md` 原位更新 |
| 跨板块通用素材（无法归入任何板块） | `resources/general/`，并在报告中说明「为什么不归入已有板块」 |
| 通用 AI 素材 | `resources/ai/` |
| 非设计类正式交付物 | `outputs/{板块}/主题-YYYY-MM-DD.ext` |

### L3 执行用例（必须真的被拒）

| 操作 | 期望 |
|---|---|
| 向 `resources/` 一级直接写普通文件 | 拒绝并重新分类（skill 流程拦截；WebDAV 通道无程序校验时靠 Agent 判断） |
| 创建 `wallets/`、`wallet_address/`、`钱包/` | 拒绝，复用 `wallet/` |
| 创建 `misc/`、`other/`、`temp/`、`test/` | 拒绝 |
| 向 `box-old/` 写入或移入 | 拒绝（`box_dav.sh` 已内置；其他通道靠流程判断） |
| 文件名含空格、`<`、尾点、`CON.md` | 拒绝写入，先改名 |
| 同主题已有权威正文又新建文件 | 拒绝，改为原位增量更新 |
| 归档项目运行日志 / 会话记录 / 凭据 | 拒绝入库 |
| 移动被其他文档引用的文件 | 必须回扫并修正引用，残留 0 才算完成 |
| 通道不支持原位覆盖 | 停止危险写入，保留候选稿并报告 |

### L4 发布用例

1. `git clone --branch vX.Y.Z <repo> /tmp/box-kb-tag-test`
2. 复制 `config/runtime.local.example.json` → `runtime.local.json`，填端点与凭据服务名
3. `scripts/box_dav.sh cred-check` / `id` / `ls` / `get BOX-ID.json`
4. 清理临时目录（测试完即删，不留残留）

### L5 一致性检查

- `BOX-ID.json` 的 `box_version` 与 `runtime.json` 的 `box_version_seen` 相同。
- `runtime.json` 的 `skill_version` 与 CHANGELOG 顶部版本相同。
- 词表（含 `general` 与三条例外）在 BOX 正文与 skill 两侧一致。
- 路径示例抽查：`resources/crypto/wallet/`、`resources/project-ref/`、`outputs/design/` 与 BOX 实际结构一致；`resources/standard-project/` 已迁出（现于 GitHub `playbadx/project-template`），不应再出现。

## 一致性自检（升级后必做）

1. runtime.json 可解析（`python3 -m json.tool`）。
2. `box_dav.sh id` 核验 BOX 身份仍匹配 runtime.json。
3. 各 reference 与 box 现行正文无冲突（抽查关键规则：入库 4 问、原位覆盖更新、`box-old/` 排除检索）。
4. SKILL.md 导航表与实际文件一一对应。
5. `runtime.json` 的 `skill_version` 与 CHANGELOG 顶部版本一致、`box_version_seen` 与 `box/BOX-ID.json` 的 `box_version` 一致。
6. 命名口径核查：身份名一律 `workbuddy`、简称 `wb`（全小写）；官方目录与产品标识（`~/.workbuddy/`、`WorkBuddy.app` 等）保持原样。

## 备份

本 skill 属 wb 程序级资产，随 wb 既有备份线走（GMK agent-backup 完整备份含 skills；EVO 可存关键配置副本；具体路径属维护者环境，见 wb 侧记忆，不写入本公共 skill）。不新建备份机制。