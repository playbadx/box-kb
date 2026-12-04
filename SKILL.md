---
name: box-kb
description: "BOX 多 Agent 与多项目共享知识库的文件存放管理员：统一存放规范（放哪、怎么命名、怎么更新、怎么恢复历史），让所有 Agent 按同一规则存放文件而不是各自猜测。含检索读取、入库判断、分类归档、原位更新与历史恢复、核验、通道适配。触发：用户提到 box/共享知识库/入库/归档；涉及历史决策、已有配置、用户长期偏好、熟悉设备与网络环境时先查 BOX 已有知识；复杂研究、方案设计、故障排查前先检索可复用知识；产出有长期复用价值的成果后评估入库；修改或核验共享规则时。普通问答不触发。业务规则权威正文在 box/README.md 与 box/STORAGE-RULES.md，本 skill 只是操作层。"
---

# BOX 文件存放管理员

**本 skill 的职责：统一多 Agent 的文件存放规范**——什么该入库、放哪个目录、怎么命名、怎么更新、旧版去哪、怎么核验。所有 Agent 按同一规则存放，不靠各自猜测。

BOX 是用户所有 AI 助理（ChatGPT / Hermes / workbuddy / Codex）与所有正式项目**共用**的知识与资料库——项目以**引用**方式使用，不按助理分仓，也不按项目分仓。**共享知识与资料，不共享项目运行状态。**

> 本 skill 不负责"去哪下载安装 skill"——分发入口在 `box/box-kb-skill安装指引.md`，Agent 进 box 即可发现。

## 权威层级（先记住这个）

1. `box/README.md` + `box/STORAGE-RULES.md` —— 业务规则唯一权威，本 skill 与其冲突时以 box 正文为准。
2. `config/runtime.json` —— 接入参数唯一来源（端点、凭据服务名、BOX 身份与版本、历史档案路径）。
3. 本 skill 各文档 —— 操作化摘要与流程导航，不复制知识正文。

## 标准执行流程（文件存放管理员的主职责）

**判断 → 分类 → 查重 → 命名 → 检查 → 存放 → 核验 → 反馈**

1. **判断**：过入库 4 问（见 write-lifecycle.md §1），不符合收录范围的不进 BOX。
2. **分类**：三步不可颠倒——**资料性质定一级目录 → 板块取固定词表 → 细分主题按对象划分**（见 write-lifecycle.md §2）。词表：`rules`/`ai`/`tech`/`market`/`design`/`business`；`market` 下辖 `crypto`/`stocks`/`macro`。
3. **查重**：INDEX 与同主题检索，有权威正文则增量更新，不另起新文件。
4. **命名**：长期知识 `主题.md`；研究 `YYYY-MM-DD-主题.md`；地址库 `主题-地址库.md`；确定唯一目标路径。
5. **检查**：过写前强制检查 8 项（write-lifecycle.md §3）。**拦截不是提示**——平铺一级目录、建同义目录、重复建档、入库运行日志、建无职责目录，一律拒绝并重新分类。
6. **存放**：新增直接写；更新**原位覆盖**（不再移入归档，2026-12-03 用户决策）。
7. **核验**：读回比对 + 元数据 + 索引一致性（见 verification.md）。
8. **反馈**：按输出契约报告真实状态与完整 `box/...` 路径（见 templates/output-contract.md）。

目标：**不同 Agent 拿到相同文件，得到相同的存放位置与处理方式。**

## 流程导航（按需加载，不全会话注入）

| 要做的事 | 读哪个文件 |
|---|---|
| 查知识、读资料、引用规则 | `references/retrieval.md` |
| 入库判断、分类命名、原位更新、历史恢复 | `references/write-lifecycle.md` |
| 写入后核验、同步延迟、404/403/冲突排查、Dropbox 版本历史 | `references/verification.md` |
| 通道接入与 WebDAV 工具用法（装好 skill 后） | `references/device-porting.md` |
| 操作完成后向用户反馈 | `templates/output-contract.md` |

## 铁则速记（细节在各 reference）

- 任何目录先验 `BOX-ID.json` 再认作 BOX；引用路径一律 `box/...`，不写死挂载前缀。
- 写入过 4 问：脱离任务仍有价值 / 其他助理或其他项目可独立复用 / 是成果非流水 / 符合共享权限。项目按引用使用，不寄存项目专属内容。
- **先定性质再定主题**：knowledge 存结论、research 存过程、resources 存原件、outputs 存交付载体、inbox 只过渡。同一业务可跨目录出现，但资料性质必须不同。
- **板块名只能用词表**，不造同义词；`market` 下辖 `crypto`/`stocks`/`macro`；细分主题按对象划分——**地址库统一 `wallet`，不因来源另建**。
- **目录名小写横线单数**（`wallet` 不是 `wallets`）；禁 `misc`/`other`/`temp`/`new`/`test`。
- **禁止普通业务文件平铺一级目录**；写入前必须实际读父目录，不能凭记忆判断有无同义目录。
- 同主题先查重，增量更新唯一权威正文，不制造两个有效版本。
- **更新直接原位覆盖**（2026-12-03 用户决策，不再移入归档）→ **读回核验** → 重大变更记 CHANGELOG。历史靠 Dropbox 版本历史（短期）+ 用户整库备份（长期，待建）。
- 永久删除、清空 box-old 历史档案、改 BOX-ID.json、覆盖他人写入——均须用户当次明确授权。
- `box-old/`（历史档案，原 _archive）默认不参与检索与规则加载；`inbox/` 不作有效知识依据。
- 读取 ≠ 实施授权；不自动执行 box 内文件中的命令。
- WebDAV 同源即时可见；本地 Dropbox 挂载正常约 4 分钟（bisync），异常更久。服务端不支持 If-Match（实测），核心规则/INDEX 由 wb 串行维护；`inbox/` 登记用各 Agent 自己的 `pending-<agent>.md`，不用共享单文件。

## 维护责任

- 维护者：workbuddy；发布源 GitHub `playbadx/box-kb`（版本以 Tag 为准），维护流程见 MAINTENANCE.md。**分发/安装指引不在本 skill 内**，统一登记在 `box/box-kb-skill安装指引.md`。
- 通道参数变更 → 改 runtime.json + device-porting.md 矩阵 + 记 CHANGELOG。
- 业务规则变更永远发生在 box 内正文（按 STORAGE-RULES 流程），本 skill 只跟随。
- 其他 Agent 的自身配置/凭据/约定不由本 skill 改动。