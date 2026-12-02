# CHANGELOG — box-kb skill

## 1.0.0 (2026-12-02)

- 首版。按用户定稿的完整分层结构创建：SKILL.md / config/runtime.json / references/{retrieval, write-lifecycle, verification, device-porting}.md / templates/output-contract.md / MAINTENANCE.md。
- 结构决策（用户 2026-12-02 确认）：保留完整分层；archiving 与 updates 合并为 write-lifecycle.md（同一写路径前后半段）；device-porting.md 写全所有 Agent 通道适配（BOX 业务规则对所有 Agent 一致，差异仅在传输通道，故由维护者 wb 统一写全）。
- 事实来源：box/README.md v3.1、box/STORAGE-RULES.md v3.1、BOX-ID.json（2026-12-02 实读核验）；通道参数来自 automation/box_dav.sh 与用户级 MEMORY.md 26a/26b。
- 业务规则权威正文保持在 box 内，本 skill 不复制知识内容。