# HiveMos 阶段 0 基线

基底为 `6eeca03ef383de6259056a87a7885cba541620fd`。从该提交导出独立副本，用本机 Wrangler 4.166.0 运行 `wrangler dev --local`，监听 `127.0.0.1:8787`。基底的 `node scripts/check.mjs` 通过。

Chromium 按 1280×900、768×900、390×844 三档视口，以浅色和暗色拍摄。11 页各 6 张，共 66 张。首次拍摄的 6 张登录页截图保留，其中显示管理员尚未同步提示。其余 60 张使用 `/data/tmp/hivemos-local` 隔离 D1 的一次性管理员会话补拍。截图中可见的临时登录名已遮盖。

| 页面 | 截图文件前缀 | HTTP |
| --- | --- | --- |
| 登录 | `login-` | 200 |
| 总览 | `overview-` | 200 |
| Agents | `agents-` | 200 |
| 云计算资源 | `machines-` | 200 |
| 记忆与 Soul | `memory-soul-` | 200 |
| MCP 与 Skills | `mcp-skills-` | 200 |
| 任务与日历 | `tasks-calendar-` | 200 |
| 保险库 | `vault-` | 200 |
| 设置 | `settings-` | 200 |
| 404 | `404-` | 404 |
| OAuth 正常授权页 | `oauth-` | 200 |

404 截图来自登录后访问不存在的路由。OAuth 截图使用 `scripts/oauth-vectors.mjs` 的本地客户端注册和授权请求构造方式，确认授权表单与权限矩阵正常渲染。一次性管理员、会话和测试客户端在本地验收后移除。
