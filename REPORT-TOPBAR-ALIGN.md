# 顶栏三件对齐报告（task/topbar-align）

按 `EXEC-BRIEF.md` 执行完毕。只改共享顶栏样式，没动 D1 / KV、生产配置、部署和 main。

## 结论

桌面端顶栏里三个可见控件——侧栏折叠钮（`.sidebar-collapse`，左）、页面大标题（`.topbar-title`）、明暗切换钮（`[data-theme-toggle]`，右）——改前竖直中心分别是 **34 / 46.5 / 50px**（最大差 16px），改后全部落在 **34px** 同一轴线上（最大差 **0px**）。顶栏总高仍是 77px，标题仍 36px，移动端不受影响。

## 复现与实测（桌面 1440×900，Chromium）

用 Playwright + 系统 Chromium 加载 `public/` 静态服务（只读，未改生产），对每一页量三个控件的 `getBoundingClientRect()`。改前基线从 `git archive HEAD public` 解出，用同一脚本、同一视口测量。

单位：px（元素盒的竖直中心，即 `(top + bottom) / 2`）。

| 页面 | 侧栏折叠钮 | 标题 | 明暗切换钮 | 最大差 |
| --- | --- | --- | --- | --- |
| 总览 `index.html` | 34 | 46.5 | 50 | **16** |
| 记忆与 Soul `memory-soul.html` | 34 | 46.5 | 50 | **16** |
| MCP 与 Skills `mcp-skills.html` | 34 | 46.5 | 50 | **16** |
| Agents `agents.html` | 34 | 46.5 | 50 | **16** |
| 设置 `settings.html` | 34 | 46.5 | 50 | **16** |

改后（同一 5 页，数值完全一致）：

| 页面 | 侧栏折叠钮 | 标题 | 明暗切换钮 | 最大差 |
| --- | --- | --- | --- | --- |
| 总览 `index.html` | 34 | 34 | 34 | **0** |
| 记忆与 Soul `memory-soul.html` | 34 | 34 | 34 | **0** |
| MCP 与 Skills `mcp-skills.html` | 34 | 34 | 34 | **0** |
| Agents `agents.html` | 34 | 34 | 34 | **0** |
| 设置 `settings.html` | 34 | 34 | 34 | **0** |

补充：标题元素盒中心是 34px；标题文字墨迹盒（Range 量字形行盒）中心是 **33.5px**，与 34px 差 0.5px，来自衬线字体上下字身不对称（36px 字、45px 行盒），在 ≤1px 容差内。三个控件的元素盒中心是精确 0px。

**关于「侧栏按钮（汉堡菜单）」的实测修正**：桌面端 `#menu-toggle`（汉堡）是 `display: none`（只在 ≤639px 的移动/抽屉出现，`shell.css:505` / `:620`）。桌面端真实可见的侧栏按钮是侧栏左上角的折叠钮 `.sidebar-collapse`（`shell.css:94`、`:706`，`sidebar-boot.js` 注入/绑定），所以上表按它测。桌面汉堡不显示是既有设计，不是本线要改的东西。

## 扫过的页面

`index.html`、`memory-soul.html`、`mcp-skills.html`、`agents.html`、`settings.html` 五页全站同构，改前/改后数值完全一致，说明问题与修法都在共享样式层，不是某页特例。登录页是独立 auth 页、无 `.topbar`，按要求未测。

## 根因（两处叠加）

1. **顶栏 flex 底对齐**：桌面 `.topbar { align-items: flex-end; padding: 24px 0 8px; }`。标题行盒 45px（36px × 1.25 行高），图标按钮 38px；底对齐只对齐两者下边缘，盒子高度不同就让中心错开 `(45 − 38) / 2 = 3.5px`（标题 46.5 vs 切换钮 50）。
2. **侧栏头与顶栏内容不在同一轴线**：侧栏折叠钮中心由侧栏 `padding-top: 16px` + 品牌行 `padding-top: 2px` + 32px 按钮决定，固定为 34px；而顶栏 24/8 的上下内边距把内容中心放在 46.5px。于是三者落在 34 / 46.5 / 50 三个高度。

## 修法（只动 `public/css/shell.css`，2 条声明）

`public/css/shell.css` 的 `@media (min-width: 640px)` 块里：

```css
.topbar {
  align-items: center;          /* was: flex-end */
  width: min(1080px, calc(100% - 64px));
  margin: 0 auto;
  padding: 11.5px 0 20.5px;     /* was: 24px 0 8px */
}
```

- `align-items: center` 让标题（45px 盒）和图标按钮（38px 盒）按中心对齐，消掉 3.5px 的中心差。
- 把顶栏内容中心下移到侧栏折叠钮所在的 34px：`11.5 + 45/2 = 34`；`11.5 + 45 + 20.5 = 77`，顶栏总高和标题字号都不变。
- 这样只改顶栏一条规则就同时对齐三者，**没有改侧栏、平板、折叠态或任何页面的单独样式**；折叠态（`.sidebar-brand-row` 36px 高）和平板图标轨下折叠钮中心同样是 34px，一并对齐。

未动 `tokens.css` / `base.css` / `pages.css` 的字体度量覆盖（另一条线 `task/title-baseline-align` 的范围），未动设置页 TOTP 的 `data-1p-ignore`。

## 附加状态复测（改后）

| 状态 | 侧栏钮 | 标题 | 切换钮 | 最大差 |
| --- | --- | --- | --- | --- |
| 1440 桌面 · 侧栏展开 | 34 | 34 | 34 | 0 |
| 1440 桌面 · 侧栏折叠 | 34 | 34 | 34 | 0 |
| 900 平板（640–1023 图标轨） | 34 | 34 | 34 | 0 |

## 移动端 390×844（不受影响）

移动端走 `@media (max-width: 639px)` 的另一套规则，本次改动只作用于 `min-width: 640px`，因此未变。实测：

| 项 | 改前 | 改后 |
| --- | --- | --- |
| 汉堡 `#menu-toggle` 中心 | 32 | 32 |
| 标题中心 | 32（墨迹 31.5） | 32（墨迹 31.5） |
| 明暗切换钮中心 | 32 | 32 |
| 最大差 | 0 | 0 |
| 顶栏高 | 65px | 65px |

## 截图（工作树内 `shots/`）

- 改前桌面 1440：`shots/topbar-align-before-1440.png`
- 改后桌面 1440：`shots/topbar-align-after-1440.png`
- 改后移动 390：`shots/topbar-align-after-390.png`
- 改前移动 390（对照）：`shots/topbar-align-before-390.png`
- 机器可读指标（逐页 top/bottom/center/display、改前后、折叠/平板）：`shots/topbar-align-metrics.json`

## 仓库检查

- `node scripts/check.mjs`：**通过**，退出码 0，末行 `check passed`；5 个 CSS 全部 `CSS ok`（含 `shell.css` 花括号平衡），全部 JS `JS ok`，暗色两份 token 声明一致。
- 其余 `scripts/*-vectors.mjs` 是服务端 / 内存 D1 的测试向量（导入 `src/*.ts`），与本条纯静态 CSS 改动无关；在本工作树的 Node v22.23.3 下跑 `perm-vectors.mjs` 会因 TS 直接导入/类型剥离未就绪而 `TOOL_PERMISSIONS undefined` 报错（脚本注明需 Node ≥23 或 `/data/workspace/node24` 的 node，本机不存在）。如实记录：未跑通，原因是运行时版本，不是本次改动。

## 没做的事

- 没改 D1 / KV、域名、Worker 名、生产配置；没有 merge 到 main；没有部署。
- 没改 `tokens.css` / `base.css` / `pages.css`（标题基线线），没碰另一工作树 `/data/workspace/openmos-title-baseline`。
- 没动设置页 TOTP 校验码框的 `data-1p-ignore`。
- `DESIGN.md` §8.2 的顶栏代码块仍写着旧的 `align-items: flex-end` / `padding: 24px 0 8px`；按本简报「预计只动 shell.css、提交只含样式＋报告＋截图」的范围，未纳入本次提交，留待设计文档单独同步。

## 提交与推送

- 本分支提交 `19fbe06`：`public/css/shell.css`（2 条声明）＋ `REPORT-TOPBAR-ALIGN.md` ＋ `shots/`（1440/390 前后截图、`topbar-align-metrics.json`）。
- 只推 `task/topbar-align`，未合 main、未部署。

