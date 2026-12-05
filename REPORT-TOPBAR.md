# 顶栏收窄报告（task/topbar-compact）

按 `BRIEF-TOPBAR.md` 执行完毕。只改顶栏，没动 D1 / KV、生产配置、部署和 main。

## 结果

| 项 | 改前 | 改后 |
| --- | --- | --- |
| 大标题字号 | 48px（`--fs-display` 上限 `3rem`） | **36px**（`--fs-display: 2.25rem`） |
| 小标题 `.topbar-lede` | 每页一行，约 40px | **已移除**（全站不再生成） |
| 顶栏总高（1750×922） | 168px（含 lede，标题卡 24→192） | **77px**（标题卡 0→77） |
| 桌面顶栏上内边距 | `40px 0 8px` | `24px 0 8px` |
| 手机顶栏（≤639px） | 65px sticky，20px 标题 | 不变（65px sticky，20px 标题，菜单键在） |

77px 落在任务要求的 75–90px 区间内。宽 1750px 时标题 36px 的单行行盒是 45px（36 × 1.25 行高），加上 24px 上内边距和 8px 下内边距即 77px。

## 改动（4 个文件，+10 / −64）

- `public/common.js`：删掉 `pageLedes` 表，`mount()` 不再创建 `.topbar-lede`、不再加 `topbar-with-lede`。卡片组件的 `options.lede`（约 327 行）与 `.lede.mem-one-line` 未动。
- `public/css/shell.css`：
  - 删掉 `.topbar-lede` 规则、`@media (min-width: 640px)` 的 `.topbar.topbar-with-lede` 块、`@media (max-width: 639px)` 的 `.topbar-lede` 块（桌面与移动两处）。
  - `.page, .topbar, .topbar-lede` 宽度规则去掉已死的 `.topbar-lede`。
  - `min-width: 640px` 块的 `.topbar` padding 由 `40px 0 8px` 改为 `24px 0 8px`。
- `public/css/tokens.css:174`：`--fs-display` 由 `clamp(2.25rem, 1.7rem + 2vw, 3rem)` 改为 `2.25rem`。确认过它只被 `.topbar-title` 使用（`grep` 全仓仅 `shell.css:428` 一处引用）。
- `DESIGN.md`：摘要表「顶栏」行、§6.4 字号表 Display 行、§8.2 桌面顶栏代码块（padding）与「页头副题」说明、§11 缩放说明、§13 阶段 3 验收、总验收清单，全部同步为 36px / 无小标题 / 24px padding。

`data-1p-ignore`（设置页 TOTP 校验码框）未动。

## 验证

本地用一份只在 worktree 外的临时配置起服务：去掉 `ai`、`vectorize`、`routes`，D1 指同名本地库，`--local`，isolated `--persist-to`。生产 `wrangler.jsonc` 未改（`git diff wrangler.jsonc` 为空）。Wrangler 4.166.0，端口 8813（改后）与 8814（改前基线，从 `main` `git archive` 解出）。

Playwright + 系统 Chromium，视口 1750×922，登录后逐页测量 `.topbar` 的外框高度、`.topbar-title` 计算字号、`.topbar-lede` 数量。改动后 5 个页面（记忆与 Soul、MCP 与 Skills、总览、Agents、设置）全部：顶栏高 77px、标题 36px、lede 数 0、`topbar-with-lede` 为 false、无横向滚动。改前同法测得：标题 48px、lede 数 1、顶栏 81px + 24px 上外边距（标题卡从 24 到 192，与简报的「168px」口径一致：81+24+40 的 lede 区）。

移动端 390×844 另测：顶栏 65px、`padding: 10px 16px`、sticky、标题 20px、lede 数 0、`#menu-toggle` 可见（display: grid）。与改动前一致。

截图（已随分支提交）：
- 改后：`verify-shots/after/{memory-soul,mcp-skills,overview,agents,settings}-1750.png`、`verify-shots/after/memory-soul-390.png`
- 改前（`main` 基线）：`verify-shots/before/{memory-soul,mcp-skills,overview,agents,settings}-1750.png`
- 机器可读指标：`verify-shots/after/meta.json`、`verify-shots/before/meta.json`

## `node scripts/check.mjs`

通过，退出码 0，末行 `check passed`。全部 `CSS ok` / `JS ok`，暗色两份声明一致。

## 截图核对（`verify-shots/`，均在 worktree 内）

`du -sh verify-shots` 约 780K。改后与改前同名对照，可直接 diff 视口内顶栏高度差。

## 提交与推送

- 分支 `task/topbar-compact` 上先后两条提交：
  - `846ad64`（`846ad64467667681e6718eaede14701a93dbc3d7`）：顶栏改动（4 个文件）+ 首版报告 + 截图。
  - 其后一条只补本报告的提交号，不改产品代码。分支尖见 `git log origin/task/topbar-compact`。
- 推送：`GIT_SSH_COMMAND="ssh -i ~/.ssh/subpanel-deploy -o IdentitiesOnly=yes" git push origin task/topbar-compact`。
- 推送后 `git ls-remote origin`：`refs/heads/main` 仍是 `d14ee6c`，没动；`refs/heads/task/topbar-compact` 指向本分支尖。main 没有合并。
- `git remote -v` 推前核对为 `git@github.com:chuyiyue/OpenMos.git`。
- 只推分支：没有合 main、没有部署。

## 没做的事

没有动 D1 / KV、域名、Worker 名、生产配置；没有 merge 到 main；没有部署。设置页 TOTP 校验码框的 `data-1p-ignore` 保持原样。
