# 检索与读取流程

## 读取顺序（固定）

1. **验身份**：读根目录 `BOX-ID.json`，确认 `box` 字段为 `BOX-MULTI-AGENT-SHARED-KB`。任何目录读到该文件并通过核验，即是 BOX，与实际挂载前缀无关。核验命令：`box_dav.sh id`。
2. **读总入口**：`box/README.md`（定位、边界、目录结构）。
3. **读存放规则**：`box/STORAGE-RULES.md`（命名、更新、核验规则）——写入前必读，只读检索可跳过。
4. **找内容**：从 `box/knowledge/INDEX.md`（知识发现入口，含权威正文和来源线索）定位目标文件；INDEX 未覆盖时按目录结构浏览：
   - `knowledge/`：rules（通用准则）/ ai / tech / market / design
   - `research/`：ai / tech / market / business / design / general
   - `resources/`：原始参考资料、素材、模板、可复用 Skill
   - `outputs/`：可独立复用的有效成果
   - `inbox/`：未分类待归档资料
5. **取文件**：`box_dav.sh get <相对路径>`，如 `box_dav.sh get knowledge/INDEX.md`。

## 排除规则

- `_archive/`（含 `recycle/`）**不参与默认检索、规则加载或执行**。仅当用户明确要求查历史版本时才进入。
- 系统同步目录（`.box-team-archive/`、`_bisync-archive` 等）不是业务目录，一律不读。
- `inbox/` 内容视为未定稿，引用时注明"未分类/待归档"。

## 通道选择

| 场景 | 通道 | 说明 |
|---|---|---|
| 常规读写 | WebDAV 5006（runtime.json `access.webdav`） | 与 NAS 磁盘同一块，零同步延迟 |
| WebDAV 不可达 | 本地 Dropbox 挂载（runtime.json `access.fallback_local`） | 隔一层 bisync，最坏差约 4 分钟；只读优先 |
| NAS 本机执行（如 Hermes 容器内） | 直接文件系统路径 | 见 device-porting.md |

## 引用规范

- 引用路径一律写 `box/...`（BOX-ID.json `path_rule`：不带前导斜杠、不带实际挂载前缀）。
- 引用规则/知识时注明其在 box 内的相对路径，便于其他 Agent 定位权威正文。
- 检索结论如与本机记忆冲突，以 box 内权威正文为准（规则类）；环境事实类需核实时效。