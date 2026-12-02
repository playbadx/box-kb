# box-kb

BOX 多 Agent 共享知识库的操作 Skill。业务规则权威正文在 BOX 内（`box/README.md`、`box/STORAGE-RULES.md`），本仓库是操作层：检索、入库判断、更新与回收站、核验、多 Agent 通道适配。

- **唯一发布源**：本仓库，正式版本以 **Tag** 为准（main 是维护工作面）。
- **维护者**：WorkBuddy（本地维护源 `~/.workbuddy/skills/box-kb/`，更新即 push + tag）。
- **可见性**：private，安装方需 playbadx 授权。

## 安装（各 Agent）

```bash
git clone https://github.com/playbadx/box-kb.git <各自skills目录>/box-kb
cd <各自skills目录>/box-kb && git checkout $(git describe --tags --abbrev=0)
cp config/runtime.local.example.json config/runtime.local.json   # 填本机差异项，不入 git
```

安装位置与凭据配置见 `references/device-porting.md`；升级 `fetch --tags` 后 checkout 新 tag。

## 通道选择（按设备，不绑定 Agent）

filesystem（NAS 本机/容器直读）· webdav_lan（局域网）· webdav_remote（外网走 fnOS 远程 WebDAV，正常 TLS）· dropbox（云端）。filesystem/dropbox 无需脚本。

WebDAV 通道验证（先在 runtime.local.json 填端点与凭据服务名）：

```bash
export BOX_ALLOW_INSECURE=1   # 仅内网自签证书；公网端点禁用，有 CA 用 BOX_CA_CERT
scripts/box_dav.sh cred-check && scripts/box_dav.sh id && scripts/box_dav.sh ls
```

## 结构

SKILL.md（入口/导航）· config/（公共参数+本地覆盖模板）· references/（检索/写入生命周期/核验/移植）· templates/（输出契约）· scripts/（WebDAV 客户端）· MAINTENANCE.md · CHANGELOG.md