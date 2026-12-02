# MAINTENANCE — box-kb 维护与发布机制

## 责任

- **维护者**：WorkBuddy（用户 2026-12-02 指定："让你维护就写全，不只写 wb 对接"）。
- **维护范围**：本 skill 全部文件，含所有 Agent 的通道适配矩阵（device-porting.md）。
- **不维护**：box 内业务规则正文（由有权 Agent 按 STORAGE-RULES 更新）；其他 Agent 自身的配置、凭据、约定。

## 发布源与安装源（2026-12-02 用户定）

- **唯一发布源：GitHub `playbadx/box-kb`（private）**，https://github.com/playbadx/box-kb 。版本以 GitHub 为准，发布打 tag（vX.Y.Z）。
- **本地维护源**：`~/.workbuddy/skills/box-kb/`（wb 用户级，即本目录，已 git 化并 track origin/main）。wb 负责在此修改、自检、commit、push、打 tag。
- **其他 Agent / 用户安装方式**：从 GitHub 拉取最新版安装到各自 skills 目录，不从 wb 本机复制：
  ```bash
  git clone https://github.com/playbadx/box-kb.git <各自skills目录>/box-kb
  # 已安装的更新：
  git -C <各自skills目录>/box-kb pull --ff-only
  ```
  安装后按 `references/device-porting.md` 调整 runtime.json 的 access 段并在各自平台存凭据。
- 副本方不承担维护；发现问题的反馈路径是提 issue 或告知用户，由 wb 在维护源修改后发布。

## 升级触发与流程

| 触发 | 动作 |
|---|---|
| WebDAV 端口/路径/凭据服务名变更 | 改 `config/runtime.json` → 同步 device-porting.md 矩阵 → CHANGELOG |
| box 版本升级（BOX-ID.json box_version 变化） | 重读 README/STORAGE-RULES → 核对各 reference 摘要是否过时 → 更新 runtime.json `box_version_seen` → CHANGELOG |
| 新 Agent 接入 | device-porting.md 增加通道行（只写通道，不写业务规则）→ CHANGELOG |
| 实操踩坑 | 补进对应 reference 的排查表 → CHANGELOG |

每次升级：版本号递增（语义化：参数/文案 patch，流程变化 minor，结构变化 major）→ 更新 runtime.json `skill_version` 与 `updated` → 记 CHANGELOG → 一致性自检 → commit + push origin main → 打 tag vX.Y.Z 并推送。**未推送 GitHub 的本地改动不算发布。**

## 一致性自检（升级后必做）

1. runtime.json 可解析（`python3 -m json.tool`）。
2. `box_dav.sh id` 核验 BOX 身份仍匹配 runtime.json。
3. 各 reference 与 box 现行正文无冲突（抽查关键规则：4 问、回收站路径、_archive 排除）。
4. SKILL.md 导航表与实际文件一一对应。

## 备份

本 skill 属 wb 程序级资产，随既有备份线走：GMK `/vol3/1001/ugreen/backup/agent-backup/buddy/`（完整备份含 skills）；EVO `/evoai/buddy/` 可存关键配置副本。不新建备份机制。