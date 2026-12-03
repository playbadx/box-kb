# MAINTENANCE — box-kb 维护与发布机制

## 责任

- **维护者**：workbuddy（用户 2026-12-02 指定："让你维护就写全，不只写 wb 对接"）。
- **维护范围**：本 skill 全部文件，含所有 Agent 的通道适配矩阵（device-porting.md）。
- **不维护**：box 内业务规则正文（由有权 Agent 按 STORAGE-RULES 更新）；其他 Agent 自身的配置、凭据、约定。

## 发布源与安装源（2026-12-02 用户定）

- **唯一发布源：GitHub `playbadx/box-kb`（private）**，https://github.com/playbadx/box-kb 。版本以 GitHub 为准，发布打 tag（vX.Y.Z）。
- **本地维护源**：`~/.workbuddy/skills/box-kb/`（wb 用户级，即本目录，已 git 化并 track origin/main）。wb 负责在此修改、自检、commit、push、打 tag。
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
6. `cred-check` 不输出密码；`id` 身份匹配。
7. 临时文件 put→get diff 一致→del 清理（在 resources/ 等可写目录）。
8. mv 功能正常；TLS 无配置时报错不降级、公网端点拒绝 insecure。
9. 条件写入行为与文档结论一致（服务端忽略 If-Match，不得声称原子）。
10. 从 GitHub 按 tag 全新 clone 到临时目录，脚本可跑通 id/ls/get（验证仓库自足性）。

## 一致性自检（升级后必做）

1. runtime.json 可解析（`python3 -m json.tool`）。
2. `box_dav.sh id` 核验 BOX 身份仍匹配 runtime.json。
3. 各 reference 与 box 现行正文无冲突（抽查关键规则：入库 4 问、原位覆盖更新、`box-old/` 排除检索）。
4. SKILL.md 导航表与实际文件一一对应。
5. `runtime.json` 的 `skill_version` 与 CHANGELOG 顶部版本一致、`box_version_seen` 与 `box/BOX-ID.json` 的 `box_version` 一致。
6. 命名口径核查：身份名一律 `workbuddy`、简称 `wb`（全小写）；官方目录与产品标识（`~/.workbuddy/`、`WorkBuddy.app` 等）保持原样。

## 备份

本 skill 属 wb 程序级资产，随既有备份线走：GMK `/vol3/1001/ugreen/backup/agent-backup/workbuddy/`（完整备份含 skills）；EVO `/evoai/workbuddy/` 可存关键配置副本。不新建备份机制。