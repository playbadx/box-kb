# CHANGELOG — box-kb skill

## 1.7.6 (2026-12-08)

标准项目模板迁出 BOX、改由 GitHub 唯一维护，skill 内 4 处指向 `resources/standard-project/` 的引用同步修正（避免指向已不存在的路径）：

- **SKILL.md**：分类例外的「`resources/standard-project/` 内部结构保留原样」删除，改为一句说明「标准项目模板不在 BOX，唯一源为 GitHub `playbadx/project-template`，BOX 只保留获取指引」。
- **references/retrieval.md**：`resources/` 浏览清单末项 `standard-project` → `project-ref`（该目录已不存在，`project-ref` 才是现存专区）。
- **references/write-lifecycle.md**：§2.2 例外表删 `resources/standard-project/` 行（`general`、`project-ref` 两行保留不变）；§4 映射表「标准项目模板」目标路径改为「不在 BOX / GitHub `playbadx/project-template`」。
- **MAINTENANCE.md**：路径抽查示例 `resources/standard-project/` 换成 `resources/project-ref/`，并注明前者已迁出、不应再出现。
- runtime.json skill_version 1.7.5→1.7.6。

**影响面**：仅路径引用与分类例外表述；存放规则、命名规则、核验流程均未变。其他 Agent 升级后无需改变自身用法，只需知道标准项目模板改从 GitHub 获取（入口 `box/标准项目模板获取指引.md`）。

**同日 BOX 侧变更**：删除 `resources/standard-project/`（备份 `box/box-old/standard-project-backup-20261208/`，108 文件），新增根目录 `box/标准项目模板获取指引.md`。

## 1.7.5 (2026-12-06)

对齐 BOX 2026-12-06 两项已确认规则，消除口径漂移（纯文案 patch）：

- **project-ref 专区登记**：SKILL.md 分类例外与铁则、write-lifecycle.md §1「不按项目建子目录」补唯一已登记例外、§2.2 例外表新增行——`resources/project-ref/` 为用户授权的项目外部参考资料专区，允许项目英文名作子目录，仅限外部参考资料，不得作为项目工作区。
- **一二级目录定位 README 约定**：write-lifecycle.md §2.6 与 SKILL.md 铁则补「新建板块目录同步配简明定位 README；局部 README 属固定入口不算平铺；box-old 不适用」。
- write-lifecycle.md 头部对应 BOX 版本 v3.6→v4.0；runtime.json skill_version 1.7.4→1.7.5（box_version_seen 维持 v4.0）。
- 同日 BOX 侧已对齐：根 README 标题/版本 v3.7.1→v4.0，STORAGE-RULES §2 平铺豁免与 §5 补 README 约定，CHANGELOG 已记。

## 1.7.4 (2026-12-06)

用户纠正：v1.7.3 的占位表述仍绑定特定机器视角（「NAS 本机」「维护者本机」），其他 Agent 无法访问该机器。统一改为 **Agent 自身接入配置规定的 BOX 目录**：

- device-porting.md filesystem 行：改「Agent 所在环境已直挂 BOX → 直读 Agent 自身接入配置规定的 BOX 目录（各环境挂载名不同，先验 BOX-ID.json）」。
- runtime.json：filesystem example_path 与 note、release.local_maintainer_path 全部去机器绑定，改「Agent/维护者自身环境，以各自配置为准」。
- runtime.local.example.json、MAINTENANCE.md 本地维护源同步通用化。
- 原则重申：BOX 定位只认 BOX-ID.json，访问路径由各 Agent 自身接入配置决定，公共 skill 不假定任何具体机器。

## 1.7.3 (2026-12-06)

用户明确：skill 指向 BOX 一律 `box/...` 相对路径，不得写死挂载绝对路径（各端挂载名不同）。全量扫描并修正：

- device-porting.md：filesystem 示例去掉真实 NAS 挂载路径，改「本机 BOX 挂载路径（以实际挂载为准，先验 BOX-ID.json）」；webdav_lan 示例去掉真实共享名/端口，改「端点见各自 runtime.local.json」。
- verification.md：探活示例去掉真实内网 IP:端口，改用 runtime.local.json 实际端点占位。
- runtime.json：filesystem/webdav_lan 示例路径占位化；`local_maintainer_path` 去个人绝对路径；**修复 box_version_seen 双键漂移**（v1.7.2 误在顶层新增 v4.0 而 box_identity 内仍 v3.7.1，现统一为 box_identity 内单键 v4.0）。
- runtime.local.example.json：两处示例同步占位化。
- MAINTENANCE.md：备份段去维护者私有绝对路径（公共仓库脱敏）。
- 脚本 box_dav.sh 本身无硬编码路径（端点/凭据均读 runtime.local.json），未改动。

## 1.7.2 (2026-12-06)

配套 BOX STORAGE-RULES v4.0 精简（389 行→137 行，章节重排为 11 节），同步引用与版本标记；纯文案 patch，不改结构与脚本。

- write-lifecycle.md：BOX 旧节号引用更新（§3.3→§3 词表例外；§14.1→§10 迁移核验）。
- runtime.json：`box_version_seen` v3.7.1→v4.0（随 BOX 正文版本）。
- 说明：skill 内部检查清单（8 项/§3）为本 skill 自身操作化摘要，编号独立于 BOX 正文章节，保留不变；skill 是 BOX 规则的超集细化，不冲突。
- BOX 侧同期变更（非本 skill 内容）：新增 knowledge/rules/rules-backup/ GitHub 规则离线备份目录；《通用长期记忆管理规范》v1.0.0 正式生效。

## 1.7.1 (2026-12-04)

第二轮独立验收后的 5 项小修，配套 BOX v3.7.1；不改结构、不加脚本。

- **迁移不再声称原子**：SKILL.md 与 write-lifecycle §9 统一改为「优先用平台原生移动，原子性以实际通道能力为准、不作保证」；「复制 → 核验 → 删原」限定为已获迁移与删除授权，不得用于普通更新。
- **skill 定位收窄**：明确本 skill 只提供操作指引，实际操作优先用 Agent 原生工具；`scripts/box_dav.sh` 为**可选**辅助、非强制运行依赖，不在其上扩展分类、校验、测试或自动维护能力（SKILL.md 铁则、device-porting、runtime.boundary 同步）。
- **取消语言一致性限制**：文件名允许中文、英文及必要组合，只要求同类文件命名**格式**一致（对应 BOX §6.1 修订）。
- **版本**：`skill_version` 1.7.0 → 1.7.1、`box_version_seen` v3.7 → v3.7.1。
- **不做**：不为 `STORAGE-RULES.md.conflict1` 增加自动清理脚本（清理须用户授权后手工执行）。

## 1.7.0 (2026-12-04)

配套 BOX v3.7。按外部独立验收意见做增量修正，并明确「skill 用指引替代脚本」的定位。

- **脚本只做传输与安全边界**：`box_dav.sh` 补 4 处安全缺口——`mkdir` 增加 BOX 身份校验、`mv` 增加目标路径受保护检查、受保护清单纳入 `CHANGELOG.md` 与 `knowledge/INDEX.md`、`box-old/` 全路径禁止写入/移入。**不新增分类校验程序**：目录层级、词表、同义目录、命名合规由 Agent 按流程判断（用户 2026-12-04 定：BOX 是存放区不是运行环境，脚本多处运行会漂移）。
- **词表补例外**：`general` 登记为受限板块；`resources/`、`outputs/` 不套 `market/` 中间层；`resources/standard-project/` 内部结构保留原样。原文档只写「同一主题跨目录用同一板块名」，未声明例外，导致 `resources/crypto/` 看似违规。
- **新增迁移核验流程**（write-lifecycle §9，对应 BOX §14.1）：迁移前引用回扫 + 指纹记录 + 通道确认；迁移后新路径读回、原路径检查、引用闭环、索引同步、报告。禁止先删后传。
- **文件名字符与跨平台约束**：非法字符、空格、首尾点、255 字节、Windows 保留名、仅大小写冲突、扩展名一致、emoji/全角标点限制。
- **固定一级目录允许为空**：澄清「按需创建」只约束业务子目录，`inbox/`、`research/` 为空不是缺陷。
- **`box-old/` 定性为封存区**：不再新增任何内容；`spec-history` 迁入记为一次性例外，不可援引。
- **账号角色写清**：`apps` 为默认维护账号（BOX 文件属主），`agent` 为备用通道且对 700 文件无读权限，**备用通道 404 不构成阻塞**；verification.md 排查表据此改写。
- **修正表述**：device-porting「最坏 4 分钟」→「正常约 4 分钟，异常更久」；verification 恢复流程章节引用由 §5 改为 §7。
- **验收改为手工清单**：MAINTENANCE 新增 L1–L5 测试层级与用例表，明确不生成测试脚本、不在 BOX 内执行。
- `runtime.json`：`skill_version` 1.6.0 → 1.7.0、`box_version_seen` v3.6 → v3.7；新增 `account_roles` 与 `boundary`（非运行环境、脚本职责边界）。

## 1.6.0 (2026-12-04)

把 BOX v3.6 新增的分类约束转成可执行流程（配套 BOX v3.6）：

- **分类改成三步**：资料性质定一级目录 → 板块取固定词表 → 细分主题按对象划分，顺序不可颠倒。原决策表只写「放 resources/」这类粗粒度目标，不强制细分主题，是 gpt 把地址库直接放 `resources/` 的直接原因。
- **新增板块词表**：`rules`/`ai`/`tech`/`market`/`design`/`business`；`market` 下辖 `crypto`/`stocks`/`macro`，不提升为一级目录。
- **细分主题按对象划分**：Meme 研究中发现的钱包地址仍归 `wallet`，不在 `meme/` 下另建地址库。地址库全局唯一 `resources/crypto/wallet/`。
- **新增写前强制检查 8 项**（入库资格/一级目录/板块主题/目录命名/文件命名/查重/路径唯一/通道可核验）。
- **拦截由「提示」改为「拒绝」**：平铺一级目录、建同义目录、重复建档、入库运行日志、建 `misc`/`other`/`temp` 类目录，一律拒绝并重新分类。
- **新增目录命名与新建判定流程**：小写横线单数、`wallet` 非 `wallets`、新建前必须实际读父目录、自主创建与须用户确认的分级。
- **inbox 并发方案修正**：原设计让多个 Agent 追加共享 `inbox/INDEX-待登记.md`，但飞牛 WebDAV 不支持 If-Match，并发会互相覆盖。改为各 Agent 写自己的 `inbox/pending-<agent>.md`。
- **补文件命名与版本表**、持续维护型资料字段要求、同名与多版本处理。
- **SKILL.md 流程**由 7 步扩为 8 步（新增「检查」），铁则速记补词表、单数、禁止平铺、地址库统一。
- **配置**：`skill_version` 1.5.2 → 1.6.0、`box_version_seen` v3.5 → v3.6。

## 1.5.2 (2026-12-03)

命名口径统一 + 消除与 BOX v3.2「原位覆盖」决策的残留冲突（配套 BOX v3.5）：

- **命名口径**：全库 `WorkBuddy` / 大写 `WB` 指代执行体处改为 `workbuddy` / `wb`（7 文件）；官方目录与产品标识（`~/.workbuddy/`、`WorkBuddy.app`、Dropbox 官方 MCP 说明中的产品名等）保持原样。
- **更新流程去矛盾**：`write-lifecycle.md` 第 3 节第 4 条原写「否则走第 4 节回收站机制」，与第 4 节已停用的声明冲突，改为「一律原位覆盖；失败或并发冲突时停止并报告」。
- **历史机制路径纠正**：已停用段落里的示例路径由 `box/_archive/recycle/...` 改为现存的 `box/box-old/recycle/...`，避免读者按不存在的路径操作。
- **SKILL.md 表述**：description 与导航表的「回收站」改为「原位更新与历史恢复」；runtime.json 说明同步。
- **脚本与模板**：`box_dav.sh` 的 `del` 提示由「请用 mv 移入 _archive/recycle/」改为「请用 put 原位覆盖」，注释同步；`output-contract.md` 回退字段改为「Dropbox 版本历史 / box-old 存量批次」。
- **配置**：`runtime.json` 的 `recycle` 键改名 `history_archive`（语义准确，无脚本依赖）；`skill_version` 1.4.2 → 1.5.2、`box_version_seen` v3.1 → v3.4→v3.5 对齐实际。
- **MAINTENANCE.md**：核验清单补两条——版本号一致性、命名口径核查。

## 1.5.1 (2026-12-03)

v1.5.0 的补充清理（用户要求「修改文件中所有的历史描述，但身份口径不变，只是运行区方便理解」）：

- `README.md`：定位改为「多 Agent 与多项目共享知识库的操作 Skill」，并明确「项目以引用方式使用 BOX，**存放职责仍由各助理承担**」。
- `SKILL.md`：4 问摘要「其他助理可独立复用」扩为「其他助理或其他项目可独立复用」；末句改为「项目按引用使用，不寄存项目专属内容」。
- 权威正文同步补充：box `knowledge/INDEX.md`（助理共享→助理与项目共享；不作为正式项目知识库→不作为项目专属知识的存放处）、`outputs/BOX规范更新-2026-12-01.md`（顶部加历史文档提示，原文不改）、README 与 STORAGE-RULES 三处读者侧「其他助理」扩为「其他助理或其他项目」。
- **身份口径未变**：写作者、维护者仍是各助理；本次只扩大「谁可以引用」，不改变助理的主体身份。

## 1.5.0 (2026-12-03)

- **定位迭代（用户决策，配套 BOX v3.4）**：BOX 由「多助理共享库」扩展为「所有 AI 助理 + 所有正式项目共享库」。项目在任意项目中可直接引用 BOX 的规则、设计规范、技术经验、模板与素材，不必逐项目重复交代同一套规范。
- **「共用」定义为引用而非寄存**：项目专属需求、方案、数据、进度、交付物与运行态仍留项目内，不写入 BOX；项目产出具有跨项目复用价值时提炼去敏后入库；**不按项目建子目录**（禁止 `box/<项目名>/`）。
- `SKILL.md`：description 与定位段同步新定位。
- `references/write-lifecycle.md`：4 问第 2 问扩为「其他助理或其他项目能否独立理解和复用」；新增引用/寄存边界段与禁止项目子目录条款。
- 权威正文同步升 **box v3.4**：`README.md`、`STORAGE-RULES.md`、`BOX-ID.json`、`CHANGELOG.md` 四文件已更新并读回核验（md5 一致）。

## 1.4.2 (2026-12-03)

- box 历史目录更名同步（用户手动 _archive→box-old，选 A 上调 bisync 阈值三端同步）：skill 内全部活跃表述改为 box-old；_archive 名称弃用不得再创建；BOX 核心规则同步升 v3.3。

## 1.4.1 (2026-12-03)

- 分发入口移至 box 根目录（用户指示：首页可见，不嵌套子目录）：`box/box-kb-skill安装指引.md`。skill 内全部引用同步。

## 1.4.0 (2026-12-03)

- **更新机制变更（用户决策）**：去掉"旧版移入 _archive/recycle"操作，改为**原位覆盖/直接修改删除**。历史保护：Dropbox 版本历史/回收站（短期）+ 用户整库定时备份（长期，**尚未建立，备份暂不做**）。存量 _archive 不删不清，仍可追溯。
- 背景：归档移动产生大量"删除"是 bisync max-delete 安全闸门误触的根因（2026-12-03 事故）；原位覆盖不产生删除，从根上消除该类摩擦。
- write-lifecycle 第 4/5 节重写，SKILL 铁则与七步流程、verification 排查表同步。
- **待同步项**：box/STORAGE-RULES.md 第 11 节（回收站机制）与新决策冲突，属核心规则修改，待用户确认后由 wb 更新。

## 1.3.0 (2026-12-03)

收敛修复（ChatGPT 二轮审查 + wb 实测确认，用户授权范围）：
- **脚本安全**：全操作 HTTP 状态码校验（失败即停，MOVE 失败不继续替换）；put/mv/del 前强制 BOX 身份校验（JSON 有效 + box 字段匹配，否则拒写）；路径防护（禁 ../越界/绝对路径/URL/空/根目录）；BOX-ID.json/README/STORAGE-RULES 受保护（须 BOX_ALLOW_PROTECTED=1）；del 须 BOX_ALLOW_DELETE=1 当次授权；端点强制 HTTPS；insecure 内网判定改 ipaddress.is_private（不再字符串前缀）。
- **配置一致性**：runtime.local.example.json 结构与脚本读取字段完全一致（access.webdav.*），复制填值即用。
- **残留清理**：runtime.json 删 install 旧口径（pull --ff-only）；MAINTENANCE 安装教程收缩为 box 分发入口指针；output-contract bisync 措辞与 verification 对齐。
- **主流程收敛**：SKILL.md 以七步存放流程为主（判断→分类→查重→命名→存放→核验→反馈），WebDAV 接入下沉 device-porting.md；write-lifecycle 增存放决策表（相同文件→相同决策）。
- **INDEX 轻量交接**：其他 Agent 新增权威知识后在 box/inbox/INDEX-待登记.md 追加行，wb 消费更新 INDEX；不建新服务。
- 实测验收：正常读写/mv/del、404 拒绝、越界拒绝、受保护拒绝、无授权 del 拒绝、HTTP 端点拒绝、错误身份端点拒写，全部通过。

## 1.2.2 (2026-12-03)

- 分发入口更名迁移（用户指示：README.md 放在 skills/ 目录会让人误以为 skill 装在该目录）：box 内改为 `box/resources/box-kb-skill安装指引.md`，skills/ 文件夹取消（standard-project-skill 历史内容移入 _archive/removed-resources-skills-20261203/，未删除）。skill 内所有引用同步。

## 1.2.1 (2026-12-03)

定位澄清（用户定稿）：**skill = 文件存放管理员**，职责是统一多 Agent 存放规范，不靠各 Agent 猜测；**分发入口只在 box**（resources/skills/README.md），skill 内部不写"去哪装 skill"。
- SKILL.md 标题/description 改为存放管理员定位，加分发入口指针。
- device-porting.md 移除"复制到 skills 目录"安装步骤，聚焦装好后的通道接入。
- README.md 安装段收缩为定位说明+box 分发入口指针（面向维护者）。

## 1.2.0 (2026-12-03)

通用性迭代（用户指示："skill 要考虑通用性，而不是只为 wb 一个人服务"；"box 里不要写连接方式和强制要求"）：
- **通道类型化**：runtime.json 改为四种通道并列（filesystem / webdav_lan / webdav_remote / dropbox），公共配置**不含任何设备专属端点/路径/凭据默认值**；实际参数全部进各自 runtime.local.json。
- **新增外网通道**：fnOS 自带远程 WebDAV 作为外网 Agent 的正式选项（公网端点强制正常 TLS，脚本拒绝 insecure）。
- **脚本去绑定**：box_dav.sh 明确"仅 WebDAV 通道可选工具"；无 local 配置时给出引导而非报错崩溃；filesystem/dropbox 通道无需任何脚本。
- device-porting / retrieval / verification / SKILL 同步去 wb 中心化表述；各 Agent 当前通道降级为"示例，非强制"。
- box 内 resources/skills/README.md 同步删除连接方式与强制验证步骤（另行按回收站机制更新）。

## 1.1.0 (2026-12-02)

安全与可移植性迭代（ChatGPT 审查 + wb 裁决，用户确认范围）：
- **凭据安全**：verification.md 移除 `-w` 存在性检查（会输出明文密码），新增 `cred-check` 子命令只判存在。
- **配置分离**：runtime.json 公共化（去设备专属路径）；新增 runtime.local.example.json + .gitignore（local 不入 git）；加载优先级 local > public；BOX 身份与安全规则不可本地覆盖。
- **脚本收编**：scripts/box_dav.sh 进仓库，clone 即用；新增 mv/cred-check；TLS 安全默认（BOX_CA_CERT 优先，BOX_ALLOW_INSECURE=1 显式且仅限内网 IP，证书失败报错 rc=90 不静默降级）。
- **If-Match 实测**：飞牛 WebDAV 忽略 If-Match（过期/伪造 ETag 均 201 覆盖），条件写入不可用；文档明确并发实际边界——核心规则/INDEX 统一 wb 串行，其他 Agent 写前读/写后验/冲突即停；不部署分布式锁。
- **版本口径**：安装/升级只 checkout 正式 Tag，不追 main；MAINTENANCE 增发布前静态+实操验收清单（不建测试框架）。
- **措辞去绝对化**：bisync"最坏4分钟"→"正常约4分钟异常更久"；404/403"就是权限"→"优先排查权限+路径/编码/服务"；Dropbox MCP 不可用加核验日期。
- **触发扩充**：description 增加历史决策/熟悉设备/复杂研究前/成果入库/共享规则核验等主动触发；普通问答不触发。
- 新增仓库 README.md。不建：自动化测试框架、分布式锁、MCP Server。

## 1.0.1 (2026-12-02)

- 发布机制定稿（用户指定）：唯一发布源改为 GitHub `playbadx/box-kb`（private），版本以 GitHub 为准；wb 本地目录为维护源（git 化 track origin/main）；其他 Agent 从 GitHub clone/pull 安装。更新 MAINTENANCE.md 与 SKILL.md 维护责任节。

## 1.0.0 (2026-12-02)

- 首版。按用户定稿的完整分层结构创建：SKILL.md / config/runtime.json / references/{retrieval, write-lifecycle, verification, device-porting}.md / templates/output-contract.md / MAINTENANCE.md。
- 结构决策（用户 2026-12-02 确认）：保留完整分层；archiving 与 updates 合并为 write-lifecycle.md（同一写路径前后半段）；device-porting.md 写全所有 Agent 通道适配（BOX 业务规则对所有 Agent 一致，差异仅在传输通道，故由维护者 wb 统一写全）。
- 事实来源：box/README.md v3.1、box/STORAGE-RULES.md v3.1、BOX-ID.json（2026-12-02 实读核验）；通道参数来自 automation/box_dav.sh 与用户级 MEMORY.md 26a/26b。
- 业务规则权威正文保持在 box 内，本 skill 不复制知识内容。