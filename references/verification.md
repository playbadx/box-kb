# 同步核验与异常处理

## 核验标准（写入后必做）

1. **读回比对**：文本文件 get 回来比对正文；JSON 必须解析通过；其他格式按能力验证内容或哈希。
2. **元数据核对**：查询实际路径、类型、大小、修改时间（`box_dav.sh ls <父目录>`）。
3. **索引一致性**：涉及 INDEX 变更时独立写入并读回。
4. 无法完整核验时**注明核验范围**，不将"发起上传/本地文件/候选稿"当作归档成功。

## 通道时效口径

| 通道 | 写入后可读性 | 说明 |
|---|---|---|
| WebDAV（局域网 5006） | **同源即时可读**（同一磁盘块） | 2026-12-01 实测：写后 NAS 侧立即可读、删后立即消失 |
| WebDAV（fnOS 远程/公网） | 同源即时（同一 NAS），网络延迟另计 | 未实测；公网必须正常 TLS 校验 |
| NAS 文件系统直读 | 立即 | 与 WebDAV 同源 |
| 本地 Dropbox 挂载 | 正常约 4 分钟，异常时可能更久 | rclone bisync 每 3 分钟一轮、单轮 40–50s；timer 挂掉则无限期 |
| Dropbox 云端（ChatGPT 侧） | 同上 bisync 周期 | 正常约 4 分钟，异常更久 |

**跨通道核验注意**：WebDAV 写入成功 ≠ Dropbox 挂载点已同步 ≠ 所有 Agent 已可见。刚写入就用本地 Dropbox 路径读不到，先等 bisync 一轮再判断；等待超过 10 分钟仍不可见才按故障排查。

## 账号与通道角色（2026-12-04 明确）

| 账号 | 角色 | 现状 |
|---|---|---|
| `apps` | **默认维护账号** | NAS 系统账号，BOX 文件属主（`apps:Users`）；SSH 直连、NAS 本地直读均以它执行。**wb 默认走这条** |
| `agent` | **备用通道** | WebDAV 备份账号；对 `700 apps:Users` 的文件**无读权限**，`box_dav.sh id` 对 `BOX-ID.json` 返回 404 |

**判断原则**：遇到 404/403 先确认当前用的是哪个账号。**备用通道（agent）权限不足属预期，不构成阻塞、不构成「BOX 损坏」的结论**，切到 apps 通道复测再下判断。

## 迁移核验

移动或改名后不能只看「新路径能读」——必须完成 write-lifecycle.md §9 的三步十项：迁移前引用回扫与指纹记录、迁移后新路径读回 + 原路径检查 + 引用闭环 + 索引同步。旧路径残留未清零即视为未完成。

## 常见异常排查

| 症状 | 根因 | 处理 |
|---|---|---|
| 根目录 ls 正常，子目录 GET 404 / PUT 403 | **先确认用的是不是默认账号**。BOX 文件属主为 `apps`（默认维护账号，与 SSH 直连同一身份）；备用账号 `agent` 对 `700 apps:Users` 的文件**无读写权限**，表现为 GET 404 / PUT 403（2026-12-04 复测：`BOX-ID.json` 对 agent 恒 404）。**这是备用通道的预期限制，不是服务故障，不构成阻塞** | 切到 apps 通道（SSH / NAS 直读 / apps 凭据的 WebDAV）继续；确需 agent 写入时请用户放开该目录组权限。**不要据此断言 BOX 损坏或任务被阻塞** |
| WebDAV 全部超时 | WebDAV 服务或网络 | 先用 `runtime.local.json` 的实际端点探活（如 `curl -sk -m 5 https://<端点>/`）；再查 NAS；降级本地 Dropbox 只读 |
| 读到 `*.conflict` 文件 | bisync 冲突保留较新者、旧者改名 | 报告用户，不擅自删除任何一侧 |
| 本地 Dropbox 看不到 box 以外内容 | 正常：小号只能看到被共享的 box/ | 不是故障 |
| 文件"消失" | 先查 Dropbox 版本历史/回收站，再查 `box-old/recycle/` 存量批次与 `.box-team-archive/`、`_bisync-archive` | 确认被覆盖/回收而非丢失；恢复走 write-lifecycle.md **第 7 节**（恢复流程） |
| 凭据失效 | 钥匙串条目被改 | `scripts/box_dav.sh cred-check`（只判存在性，**不输出密码**）；失效请用户更新，不明文落盘。禁止用 `-w` 做存在性检查——那会把明文密码打进工具结果与会话历史 |

## 版本历史（Dropbox 侧，需 NAS rclone token）

- 列版本：`POST api.dropboxapi.com/2/files/list_revisions`，body `{"path":"/box/xx","mode":"path","limit":50}`。
- 取旧版：`GET content.dropboxapi.com/2/files/download`，头 `Dropbox-API-Arg: {"path":"/box/xx","rev":"..."}`（**path 与 rev 必须同时给**；路径已变则 409）。
- token 只在 NAS 进程内使用，不落地不输出。小号是 Basic，版本历史仅 30 天。
- 官方 Dropbox MCP 在 workbuddy 不可用（Dropbox 关闭动态客户端注册，截至 2026-12-01 核验）；后续如需接入先重新验证，不要直接加回 mcp.json。

## 禁止事项

- 清空回收站 / 永久删除：须当次明确授权。
- 修改 `BOX-ID.json`：须用户明确授权。
- 并发冲突时强行覆盖、无授权删除原件、迁移无关文件、改变共享权限。
## 条件写入（If-Match）实测结论 — 2026-12-02

对飞牛 WebDAV 5006 用临时文件实测（resources/ 下，测后已清理）：

| 测试 | 结果 |
|---|---|
| PROPFIND 取 ETag | 返回正常（如 "18ed7ad751b639ffc"） |
| 正确 ETag + If-Match PUT | 201 覆盖 |
| **过期 ETag** + If-Match PUT | **仍 201 覆盖（期望 412）→ 服务端忽略 If-Match** |
| **伪造 ETag**（"bogus-etag-000"） | **仍 201 覆盖 → 确认不支持条件写入** |

**结论：该服务端不支持条件写入，脚本不提供此能力、不假装原子。** 并发控制的实际边界：
1. 核心规则（README/STORAGE-RULES）、INDEX 及关联文件更新**统一由 workbuddy 串行执行**。
2. 其他 Agent 写入：写前读最新原件与修改时间 → 写后立即读回核验 → 发现内容被他人变更即停止并报告，不覆盖。
3. 三通道（WebDAV/NAS 直写/Dropbox bisync）之间无法互斥，这是已知限制，不部署分布式锁。
