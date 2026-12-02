# 同步核验与异常处理

## 核验标准（写入后必做）

1. **读回比对**：文本文件 get 回来比对正文；JSON 必须解析通过；其他格式按能力验证内容或哈希。
2. **元数据核对**：查询实际路径、类型、大小、修改时间（`box_dav.sh ls <父目录>`）。
3. **索引一致性**：涉及 INDEX 变更时独立写入并读回。
4. 无法完整核验时**注明核验范围**，不将"发起上传/本地文件/候选稿"当作归档成功。

## 通道时效口径

| 通道 | 写入后可读性 | 说明 |
|---|---|---|
| WebDAV 5006 | **立即可读**（同一磁盘块） | 2026-12-01 实测：写后 NAS 侧立即可读、删后立即消失 |
| NAS 文件系统直读 | 立即 | 与 WebDAV 同源 |
| 本地 Dropbox 挂载 | 最坏约 4 分钟 | rclone bisync 每 3 分钟一轮、单轮 40–50s |
| Dropbox 云端（ChatGPT 侧） | 同上 bisync 周期 | ChatGPT 改动回流本地同样最坏 4 分钟 |

**跨通道核验注意**：WebDAV 写入成功 ≠ Dropbox 挂载点已同步 ≠ 所有 Agent 已可见。刚写入就用本地 Dropbox 路径读不到，先等 bisync，不是故障。

## 常见异常排查

| 症状 | 根因 | 处理 |
|---|---|---|
| 根目录 ls 正常，子目录 GET 404 / PUT 403 | **权限问题**：agent(uid 1003, gid 1001) 对该子目录无读写（历史上 700 apps:Users 导致） | 不是服务故障；请用户放开该子目录权限（2026-12-01 已授权放开过一次） |
| WebDAV 全部超时 | 5006 服务或网络 | 先 `curl -sk -m 5 https://192.168.20.176:5006/` 探活；再查 NAS；降级本地 Dropbox 只读 |
| 读到 `*.conflict` 文件 | bisync 冲突保留较新者、旧者改名 | 报告用户，不擅自删除任何一侧 |
| 本地 Dropbox 看不到 box 以外内容 | 正常：小号只能看到被共享的 box/ | 不是故障 |
| 文件"消失" | 先查 `_archive/recycle/` 批次与 `.box-team-archive/`、`_bisync-archive` | 确认被归档/回收而非丢失；恢复走 write-lifecycle.md 第 5 节 |
| 凭据失效 | 钥匙串条目被改 | `security find-generic-password -s box-webdav-gmk-5006 -w` 验证存在性；失效请用户更新，不明文落盘 |

## 版本历史（Dropbox 侧，需 NAS rclone token）

- 列版本：`POST api.dropboxapi.com/2/files/list_revisions`，body `{"path":"/box/xx","mode":"path","limit":50}`。
- 取旧版：`GET content.dropboxapi.com/2/files/download`，头 `Dropbox-API-Arg: {"path":"/box/xx","rev":"..."}`（**path 与 rev 必须同时给**；路径已变则 409）。
- token 只在 NAS 进程内使用，不落地不输出。小号是 Basic，版本历史仅 30 天。
- 官方 Dropbox MCP 在 WorkBuddy 不可用（动态注册被关），不要再加。

## 禁止事项

- 清空回收站 / 永久删除：须当次明确授权。
- 修改 `BOX-ID.json`：须用户明确授权。
- 并发冲突时强行覆盖、无授权删除原件、迁移无关文件、改变共享权限。