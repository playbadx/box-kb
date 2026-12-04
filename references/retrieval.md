# 检索与读取流程

## 读取顺序（固定）

1. **验身份**：读根目录 `BOX-ID.json`，确认 `box` 字段为 `BOX-MULTI-AGENT-SHARED-KB`。任何目录读到该文件并通过核验，即是 BOX，与实际挂载前缀无关。核验：读该文件比对 `box` 字段（WebDAV 通道可用 `scripts/box_dav.sh id`）。
2. **读总入口**：`box/README.md`（定位、边界、目录结构）。
3. **读存放规则**：`box/STORAGE-RULES.md`（命名、更新、核验规则）——写入前必读，只读检索可跳过。
4. **找内容**：从 `box/knowledge/INDEX.md`（知识发现入口，含权威正文和来源线索）定位目标文件；INDEX 未覆盖时按目录结构浏览：
   - `knowledge/`：rules（通用准则）/ ai / tech / market（crypto|stocks|macro）/ design / general
   - `research/`：ai / tech / market（crypto|stocks|macro）/ business / design / general
   - `resources/`：crypto（wallet|meme|airdrop|defi）/ stocks / macro / ai / design / general / standard-project
   - `outputs/`：design / {板块}
   - `inbox/`：未分类待归档资料
5. **取文件**：用本设备通道读取相对路径，如 `knowledge/INDEX.md`（WebDAV 通道可用 `scripts/box_dav.sh get`；文件系统/Dropbox 直接读）。

## 排除规则

- `box-old/`（历史档案，原 `_archive/`，2026-12-03 更名；含 `recycle/` 存量批次）**不参与默认检索、规则加载或执行**。仅当用户明确要求查历史版本时才进入。
- 系统同步目录（`.box-team-archive/`、`_bisync-archive` 等）不是业务目录，一律不读。
- `inbox/` 内容视为未定稿，引用时注明"未分类/待归档"。

## 通道选择

通道按设备自选（详见 device-porting.md），读取顺序与规则**与通道无关**：

| 场景 | 通道 | 时效 |
|---|---|---|
| NAS 本机 / 容器内 | 文件系统直读 | 同源即时 |
| 局域网设备 | WebDAV（如飞牛 5006） | 同源即时 |
| 外网设备 | fnOS 远程 WebDAV 或其他安全隧道 | 同源即时（同一 NAS） |
| 云端 / 无直连 | Dropbox 连接器或本地挂载 | bisync 正常约 4 分钟，异常更久 |

## 引用规范

- 引用路径一律写 `box/...`（BOX-ID.json `path_rule`：不带前导斜杠、不带实际挂载前缀）。
- 引用规则/知识时注明其在 box 内的相对路径，便于其他 Agent 定位权威正文。
- 检索结论如与本机记忆冲突，以 box 内权威正文为准（规则类）；环境事实类需核实时效。