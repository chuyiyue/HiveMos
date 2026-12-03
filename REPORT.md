# OpenMos 改名报告（loop1 / task/rename-openmos）

基线已现场核对。`git fetch origin` 之后：

- `HEAD` = `69880dee318848fa1ed6633f3b265444086a71d8`
- `origin/main` = 同一个提交（短号 `69880de`）

工作树从 `/data/workspace/hivemos-design-phase01` 拉出：`/data/workspace/hivemos-rename-openmos`，分支 `task/rename-openmos`。没有动另一个 worktree `hivemos-project-list-cleanup`。

生产没有动：没有 `--remote`，没有部署，没有合 main，没有改 D1 / KV / 域名 / Worker。

## 盘点摘要

改前清单在 `RENAME-INVENTORY.md`（192 处 `hivemos` 大小写变体 + 3 处独立 token `mos`）。

改了的范围（61 个已跟踪文件，+182 / −169）：

- 用户可见品牌：页面标题、`.brand-name`、登录页、404、OAuth 授权页文案、README、DESIGN.md、docs、MCP `serverInfo.name`、下游 `clientInfo.name`，全部 HiveMos → OpenMos。
- 内部标识：注释、User-Agent、TOTP issuer、备份说明、日历 PRODID、本地存储键、会话与 GitHub Cookie 名、自定义事件、`OPENMOS_MODULES`、健康检查 `service`、下载文件名、备份格式串 `openmos.backup`。新验证码导出写 `app: "openmos"`。
- `public/` 里已经没有 `HiveMos` 或 `hivemos`。

没改的门：

| 门 | 现状 | 原因 |
| --- | --- | --- |
| (a) Worker 脚本名 | `wrangler.jsonc` 的 `name` 仍是 `hivemos`。`WORKERS_DEV_URL` 仍是 `https://hivemos.lokfu.workers.dev` | 1101 里 openmos 这个名字有举报记录。当前生产是好的 |
| (b) D1 | 库名 `hivemos`，id `6c07d734-ca39-41ea-ba81-2a392e4abdf2`，绑定名 `DB`。`sync-admin.mjs`、`export-d1-manual.mjs`、`oauth-vectors.mjs` 里的 wrangler 库名参数没改 | D1 不能原地改名。改名等于建库加迁数据 |
| (c) 域名 | `mos.loko.pp.ua`、`mos.1791147.xyz`，以及 `CUSTOM_DOMAIN` | 生产域名 |
| (d) KV | 没有。`wrangler.jsonc` 无 `kv_namespaces`，源码无 KV 绑定 | 只登记 |
| Vectorize | 索引名仍是 `hivemos-memories`（`wrangler.jsonc`、`src/env.ts`、`src/memory-vector.ts`） | 和生产库同一类资源。改 `index_name` 会让下次部署指到不存在的索引。等她定，本线没改 |
| 迁移 | `migrations/0009_machines.sql`、`0014_cleanup_seeds.sql`、`0077_vault_guide.sql` 的历史种子和注释 | 只登记 |
| `custom.hivemos` | 本仓库没有这个目录 | 只登记，没有改任何目录名 |
| logo | `public/logo-mark.png`、`public/logo-mark-128.png` | 无字点阵标 |
| `data-1p-ignore` | `public/common.js` 仍会给密钥类输入补上；设置页验证码框没有被改 | 2026-12-04 已关闭项 |
| DESIGN.md 历史路径 | `/workspace/hivemos-design/...` 两处 | 当时的工作目录，不是现行标识 |
| 验收记录 | `acceptance-shots-claude/before/BASELINE.md` 仍写 HiveMos | 历史记录 |

`package.json` 本来就不存在。

验证码导入兼容：新导出是 OpenMos JSON（`app: "openmos"`）。导入仍认改名前的 `app: "hivemos"` 和请求里的 `format: "hivemos"`，旧文件还能导回。这是 `src/vault-totp.ts` 的 `LEGACY_TOTP_APP` 和 `src/vault-http.ts` 里那两行，复核 grep 会看到。

## 仓库改名

- 之前：`chuyiyue/HiveMos`
- 命令：`gh repo rename OpenMos --repo chuyiyue/HiveMos --yes`
- 之后：`gh repo view chuyiyue/OpenMos` → `chuyiyue/OpenMos` `https://github.com/chuyiyue/OpenMos`
- 本地 origin 已改为 `git@github.com:chuyiyue/OpenMos.git`
- `git ls-remote origin`（SSH key `~/.ssh/subpanel-deploy`，`IdentitiesOnly=yes`）：

```
69880dee318848fa1ed6633f3b265444086a71d8	HEAD
69880dee318848fa1ed6633f3b265444086a71d8	refs/heads/main
```

这是改名后、推本分支之前的 main。GitHub 改名自带旧地址重定向。

第一次推上去之后的 `git ls-remote origin`：

```
69880dee318848fa1ed6633f3b265444086a71d8	refs/heads/main
8cd0b566067dd8f0e373725952cd27cb3a6f0dd0	refs/heads/task/rename-openmos
```

`8cd0b56` 是改名提交。本段是后补的核对，不改产品代码。main 仍是 `69880de`。没有合 main，没有部署。

## `node scripts/check.mjs`

通过，退出码 0。`public/css/` 下每个样式表都是 `CSS ok`，暗色 token 与系统暗色声明一致。`public/` 下每个脚本都是 `JS ok`。末行是 `check passed`。

## 本地实测

`wrangler dev` 不能直接拿生产 `wrangler.jsonc` 起：`ai` 绑定会去开远程代理，这个环境没有 `CLOUDFLARE_API_TOKEN`，进程退出。生产配置文件没有改（`git diff` 对 `wrangler.jsonc` 为空）。

本地用一份临时配置：去掉 `ai`、`vectorize`、`routes`，D1 名和 id 与生产声明相同，`--persist-to /tmp/hivemos-rename-state`。只跑了 `--local`。迁移在这份隔离库上应用，插入一个合成管理员后打开登录、总览、设置。测完已删除临时配置、`.dev.vars` 和 `/tmp/hivemos-rename-state`。

端口 `127.0.0.1:8801`。Playwright core + 系统 `/usr/bin/chromium`，无头，视口 1280×800。

| 页 | 改前 | 改后 |
| --- | --- | --- |
| 登录 | 标题「登录 · HiveMos」，品牌 HiveMos，表单可填 | 标题「登录 · OpenMos」，品牌 OpenMos。提交后进入总览 |
| 总览 | 标题「总览 · HiveMos」，统计卡片、最近动态、告警都渲染，无页面异常 | 标题「总览 · OpenMos」，同一套卡片仍在，无页面异常 |
| 设置 | 标题「设置 · HiveMos」。分区：管理员账号、会话管理、功能设置、同步与备份、系统信息。账号区能读到用户名和角色 | 标题「设置 · OpenMos」。同一套分区。两步验证显示「未启用」，按钮在。无页面异常 |

改后接口：

- `GET /api/health` → `{"ok":true,"service":"openmos"}`
- 登录 `Set-Cookie` 名是 `openmos_session`（改前是 `hivemos_session`）
- `GET /api/overview` 返回统计，页面数字与之一致（迁移种子留下 1 个 MCP、1 个日历，合成库，不是生产）
- `GET /api/system/info` 仍回报 `database_name: "hivemos"`、`domain: "mos.loko.pp.ua"`、`workers_dev_url: "https://hivemos.lokfu.workers.dev"`。这是三个门的运行时镜像，设置页「系统信息」会显示它们。品牌不是这三处

设置页「创建时间」显示 2023-11-14，是合成账号插入时用的固定时间戳，只存在于已删除的本地库。

## grep 复核

`public/` 用户可见脚本和页面：

```
rg -n 'HiveMos|hivemos' public -g '!*.png'
```

无匹配。

全仓（排除 `.git`、`.wrangler`、`node_modules`、`rename-shots`、本清单的引用文件 `RENAME-INVENTORY.md`、历史验收目录 `acceptance-*`）：

```
rg -n -i --hidden -g '!.git' -g '!.wrangler' -g '!node_modules' -g '!rename-shots' -g '!RENAME-INVENTORY.md' -g '!acceptance-*' 'HiveMos|hivemos'
```

33 行，都是门、迁移、历史路径，或验证码旧格式兼容：

```
wrangler.jsonc:3:  "name": "hivemos",
wrangler.jsonc:23:  "vectorize": [{ "binding": "MEMORY_VECTORS", "index_name": "hivemos-memories" }],
wrangler.jsonc:34:      "database_name": "hivemos",
wrangler.jsonc:35:      // 部署前用 wrangler d1 create hivemos 回填
docs/UI_ARCHITECTURE.md:276:wrangler.jsonc          name: hivemos，assets: ./public，D1 绑定 DB，main: src/index.ts
docs/UI_ARCHITECTURE.md:308:`wrangler.jsonc` 的 `compatibility_date` 是 `2026-10-30`。`assets.run_worker_first` 是 `["/*"]`，请求先进入 Worker，会话通过后才 `env.ASSETS.fetch`。`html_handling` 为 `auto-trailing-slash`，找不到页面时用 `404.html`。D1 绑定名 `DB`，库名 `hivemos`，`database_id` 部署前再填。门禁细则见第 11 节。
docs/UI_ARCHITECTURE.md:444:`wrangler.jsonc` 的 D1 绑定名是 `DB`，`database_name` 是 `hivemos`，`database_id` 先留空字符串。部署前执行 `npx wrangler d1 create hivemos`，把返回的 UUID 填回 `database_id`，再执行 `npx wrangler d1 migrations apply hivemos --remote`。本地预览用 `--local`。
docs/MCP_REGISTRY.md:188:种子写在 `migrations/0002_mcp_registry.sql` 末尾，没有单独的 `seed.sql`。`npx wrangler d1 migrations apply hivemos --local`（或 `--remote`）会建表并插入这两行。说明里都标了「种子条目」。
docs/MCP_REGISTRY.md:202:npx wrangler d1 migrations apply hivemos --local
src/env.ts:45:  // 记忆向量索引（hivemos-memories）。本地 dev 不绑定，搜索与回填自动降级。
src/vault-http.ts:543:  // 改名前面板和已保存的请求用 hivemos。认得，按 openmos 导出。
src/vault-http.ts:544:  const formatValue = rawFormat === "hivemos" ? "openmos" : rawFormat;
src/system-http.ts:26:const DATABASE_NAME = "hivemos"; // d1_databases[0].database_name
src/system-http.ts:28:const WORKERS_DEV_URL = "https://hivemos.lokfu.workers.dev"; // workers_dev subdomain
src/memory-vector.ts:1:// 记忆向量：Workers AI（@cf/baai/bge-m3）+ Vectorize（hivemos-memories）。
src/vault-totp.ts:1201:// 判定的公共入口：`app:"openmos"`（改名前的导出是 `app:"hivemos"`）或
src/vault-totp.ts:1203:const LEGACY_TOTP_APP = "hivemos";
src/vault-totp.ts:1217:// 导入仍认改名前的 app/format 值 hivemos）、aegis
.github/workflows/deploy.yml:13:#                          run D1 commands against the hivemos database
.github/workflows/deploy.yml:14:#   CLOUDFLARE_ACCOUNT_ID  Cloudflare account that owns the hivemos Worker
migrations/0077_vault_guide.sql:3:-- （没有 token / password / secret / value 类列名）；HiveMos 对
migrations/0014_cleanup_seeds.sql:4:DELETE FROM machines WHERE id IN ('pc_hk', 'pc_local', 'sv_sg', 'sv_sh', 'wk_hivemos', 'wk_mail', 'wk_sms');
migrations/0009_machines.sql:55:  ('wk_hivemos', 'worker', 'hivemos', '', '', '本控制面', '最新提交', 'active', '',
DESIGN.md:476:- 目标：标志用陶土色点阵、透明底。已生成参考文件：`/workspace/hivemos-design/assets/logo-mark.png`（512×512，53,988 B）和 `logo-mark-128.png`（128×128，18,707 B）——就是把现有 `logo.png` 的亮度当 alpha、颜色填 `#CC785C`，**图形没动，只改色**。agent 复制 128 版到 `public/logo-mark.png`，把各页 `.mark img` 的 `src` 换成 `/logo-mark.png`（`sed` 一遍），并把 `/logo-mark.png` 加进 `src/index.ts` 的 `PUBLIC_ASSETS`（登录页要用）。
DESIGN.md:844:| `public/logo-mark.png` | 3 | 新增（参考 `/workspace/hivemos-design/assets/logo-mark-128.png`） |
README.md:121:npx wrangler d1 create hivemos
README.md:135:npx wrangler d1 migrations apply hivemos --local
scripts/sync-admin.mjs:22:const DB = "hivemos";
scripts/oauth-vectors.mjs:140:  execFileSync("npx", ["wrangler", "d1", "execute", "hivemos", "--local", "--command", command], {
scripts/oauth-vectors.mjs:181:execFileSync("bash", ["-c", "yes | npx wrangler d1 migrations apply hivemos --local"], {
scripts/export-d1-manual.mjs:2:// Manual full dump of the hivemos D1 database (schema + data as SQL),
scripts/export-d1-manual.mjs:25:    ["wrangler", "d1", "execute", "hivemos", "--remote", "--json", "--command", sql],
scripts/export-d1-manual.mjs:51:lines.push("-- Database: hivemos (6c07d734-ca39-41ea-ba81-2a392e4abdf2)");
```

独立 token `mos`（词界）仍只有生产域名两处配置加 `CUSTOM_DOMAIN`，外加盘点文件里的原文引用。

`RENAME-INVENTORY.md` 和 `acceptance-shots-claude/before/BASELINE.md` 里还有改前原文。清单必须引用旧名字。验收记录是历史。

## 截图

都在工作树里，并随分支提交。每张约几十 KB，两个目录各 192 KB。

- 改前：`rename-shots/before/login.png`、`rename-shots/before/overview.png`、`rename-shots/before/settings.png`
- 改后：`rename-shots/after/login.png`、`rename-shots/after/overview.png`、`rename-shots/after/settings.png`
- 机器可读的标题和品牌：`rename-shots/before/meta.json`、`rename-shots/after/meta.json`

## 等她定，本线没做

1. Worker 脚本名要不要从 `hivemos` 改成 `openmos`。不建议在没单独评估 1101 之前改。当前生产 Worker `hivemos`（版本 `0df2a021` / `BUILD_ID 69880de`）没动。
2. D1 `hivemos` 要不要建新库迁移。
3. 域名 `mos.loko.pp.ua`、`mos.1791147.xyz` 要不要换。
4. Vectorize 索引 `hivemos-memories` 要不要新建并改绑定。KV 没有可改的。
5. 合 main 和部署。按口径，等她明确说「推、合、部署」里的合与部署。分支本身会推上 GitHub。

部署之后才会发生、现在不会发生的事：

- Cookie 改名，已登录会话全部失效，需要重新登录。
- `localStorage` 键从 `hivemos-*` 换成 `openmos-*`，主题、侧栏收起、表格尺寸、头像最近使用、凭据提示会回到默认。
- 新显示的 TOTP issuer 是 OpenMos。已经加进验证器的旧条目名称不变，验证码算法不变，不需要为了改名去重绑，除非她希望验证器里的名字也变。
- 健康检查字段从 `service: "hivemos"` 变成 `service: "openmos"`。有外部探测在对这个字符串的话，要一起改。

## 阻塞

没有。仓库改名和 SSH 推送所用的身份都可用。gh 登录的是 chuyiyue，没有开浏览器。
