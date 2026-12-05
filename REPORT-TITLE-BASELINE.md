# 中英混排标题基线对齐报告

- 工作树：`/data/workspace/openmos-title-baseline`
- 分支：`task/title-baseline-align`，基线 `origin/main 30d4d66`
- 修复提交：`4b344e7fb7b3e78571d80f1974d12b7dd9498ba7`
- 范围：只改标题字体栈与标题选择器；未改 D1/KV、生产配置、设置页 TOTP 输入框（`data-1p-ignore`）、其他工作树，未合并 main、未部署。

## 1. 复现方法

按 README 的本地方法起服务：

```bash
npx wrangler d1 migrations apply hivemos --local
npx wrangler dev --port 8787 --local
```

用真实 Chromium（Playwright，viewport 390×844、deviceScaleFactor 2）登录后逐页打开。每个混排标题做三类测量：

1. `Range.getClientRects()`：分别框住中文字符、拉丁字符和整段，记录行盒 top/bottom。
2. `CanvasRenderingContext2D.measureText`：用元素计算后的字体与字号，取 `actualBoundingBoxAscent/Descent`（字形墨迹）与 `fontBoundingBoxAscent/Descent`（字体框，即决定基线和行盒的度量）。
3. 像素抽查：对 390px 下的 `订阅 Agents` 做元素截图并按列统计墨迹上下沿，与 canvas 数据交叉验证。

测量脚本一次跑 8 个页面，输出 JSON 与截图见 `shots-title-baseline/`。

### 指标口径

- **字体框基线差（font baseline offset）** = CJK 实际字体的 `fontBoundingBoxAscent` − 拉丁字体（Newsreader/Inter）的 `fontBoundingBoxAscent`。这是两套字体在行盒里基线和行高不一致的直接数值。
- **墨迹顶部差（ink top）** = 拉丁字符墨迹顶 − 中文字形墨迹顶（负值表示中文更高）。
- **墨迹底部差（ink bottom）** = 中文字形墨迹底 − 拉丁字符基线（正值表示中文墨迹向下越出基线）。
- **Range 行盒差** = 中文 Range 与拉丁 Range 的 `top/bottom` 差值。

## 2. 根因（实测，不是猜测）

用 fontTools 直接读两份自托管字体：

| 字体 | unitsPerEm | hhea ascent/descent | 关键字形墨迹 y 范围 |
| --- | --- | --- | --- |
| Newsreader | 2000 | 1470 / −530 → 73.5% / 26.5% | `A`：0…1372（cap 高 68.6%） |
| Noto Serif SC | 1000 | 1151 / −286 → 115.1% / 28.6% | `阅`：−78…838；`订`：−78…836 |

在标题栈 `Newsreader, Noto Serif SC` 中：

- 24px 时字体框 ascent 为 18px vs 28px，**基线/行盒差 10px**；中文墨迹顶部比拉丁高 4px，底部越出基线 2px。
- 36px（桌面顶栏）时字体框 ascent 为 26px vs 41px，**基线/行盒差 15px**；墨迹顶部高 6px，底部越出 2–3px。
- 20px 时差 8px，墨迹顶部高 3px。

Range 行盒测量显示：中文与拉丁的 Range rect 完全同 top/bottom（差值 0），说明 CSS 行盒的 alphabetic baseline 本身是共享的；真正错位的是 **两套字体的字体框上升量（决定基线在行盒里的位置）与 Noto 汉字偏大的墨迹高度**。这也解释了为什么只截图看会觉得“中文悬在上面”。

## 3. 修复

在 `public/css/tokens.css` 增加标题专用 CJK 衬线族（复用同一份 `noto-serif-sc-400.woff2`，不新增字体体积）：

```css
@font-face {
  font-family: "Noto Serif SC Title";
  src: url("/fonts/noto-serif-sc-400.woff2") format("woff2");
  font-weight: 400; font-style: normal; font-display: swap;
  size-adjust: 88%;
  ascent-override: 83.52%;   /* 83.52% × 88% = 73.5% */
  descent-override: 30.11%;  /* 30.11% × 88% = 26.5% */
  line-gap-override: 0%;
}
```

- `size-adjust: 88%` 把汉字墨迹高度归一到 Newsreader 的 cap 高附近（实测顶部差从 −3/−4/−6px 收到 −1/−2px）。
- `ascent/descent-override` 按 size-adjust 换算后正好落在 73.5% / 26.5%，与 Newsreader 的 hhea 度量一致，字体框基线差归零。
- 新增 `--font-serif-title`，把 `base.css` 的标题选择器改为它：`h1, h2, .empty-title, .modal-title, .brand-name, .auth-title`。
- `pages.css` 里两个衬线标题也改用该变量：`.mcp-project-card .record-name`（卡片标题，例：`Cloud Mail 邮件`）、`.mcp-project-dialog :is(.manage-info-name, h3)`。
- 正文/阅读 `.prose` 仍用原 `--font-serif` 与未调整的 Noto Serif SC，字号和字宽不变。

## 4. 扫描结果：所有混排标题（390px）

`inkTop` / `inkBottom` / `fontBaselineOffset`，单位 px；负 inkTop 表示中文更高。

| 页面 | 元素 | 文本 | 字号 | inkTop 前→后 | inkBottom 前→后 | 字体框基线差 前→后 | 结果 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Agents | `h2`（分区标题） | 订阅 Agents | 24 | −4 → −1 | +2 → +2 | 10 → 0 | 已修复 |
| 记忆与 Soul | `h1.topbar-title` | 记忆与 Soul | 20 | −3 → −1 | +2 → +2 | 8 → 0 | 已修复 |
| MCP 与 Skills | `h1.topbar-title` | MCP 与 Skills | 20 | −3 → −1 | +2 → +1 | 8 → 0 | 已修复 |
| 记忆与 Soul | `p.empty-title` | 还没有 Soul | 20 | −3 → −1 | +2 → +2 | 8 → 0 | 已修复 |
| MCP 与 Skills | `h3.record-name`（MCP 卡片） | Cloud Mail 邮件 | 20 | −3 → −1 | +2 → +1 | 8 → 0 | 已修复 |
| Agents | `h3.record-name`（Agent 卡片，sans） | 订阅 Agent 一号 | 20 | −4 → −4 | +2 → +2 | 4 → 4 | 界面 sans，未改（见 §7） |
| 各页侧栏 | `span.device-name`（sans） | 订阅 Agent 一号 | 15 | −2 → −2 | +2 → +2 | 1 → 1 | 界面 sans，未改（见 §7） |

页面上其余纯中文或纯英文标题（总览、云计算资源、任务与日历、保险库、设置等）不涉及混排，未列入。

Range 行盒差：以上所有元素在修复前后，中文与拉丁的 `getClientRects()` top/bottom 均相同，差值 **0px → 0px**（证明基线本来共享，问题在字体框与墨迹）。

### 像素抽查（390px，`订阅 Agents`，dpr=2）

修复前元素截图按列统计：中文墨迹 top=2、bottom=45；拉丁 `A` top=8、bottom=41。中文顶部高 6 设备像素（3 CSS px），底部越出 4 设备像素（2 CSS px），与 canvas 的 −4/+2 一致。

## 5. 桌面验证（1440×900）

修复同样作用于桌面，但只改变标题内 CJK 字形度量，不影响布局：

| 元素 | 字号 | inkTop 前→后 | inkBottom 前→后 | 字体框基线差 前→后 |
| --- | --- | --- | --- | --- |
| `h1.topbar-title` 记忆与 Soul | 36 | −6 → −2 | +2 → +2 | 15 → 0 |
| `h1.topbar-title` MCP 与 Skills | 36 | −6 → −2 | +3 → +2 | 15 → 0 |
| `h2` 订阅 Agents | 24 | −4 → −1 | +2 → +2 | 10 → 0 |
| MCP 卡片 `Cloud Mail 邮件` | 20 | −3 → −1 | +2 → +1 | 8 → 0 |

8 个页面在 1440px 下 `document.documentElement.scrollWidth === window.innerWidth`（全部 OK，无横向溢出），`.page` 宽 1080px、桌面标题字号 36px / 行高 45px 均未变。

## 6. 截图

390px（viewport 390×844，dpr 2）：

- `shots-title-baseline/before-390-agents.png` / `after-390-agents.png`（分区标题 `订阅 Agents`）
- `shots-title-baseline/before-390-mcp-skills.png` / `after-390-mcp-skills.png`（`MCP 与 Skills`、卡片 `Cloud Mail 邮件`）
- `shots-title-baseline/before-390-memory-soul.png` / `after-390-memory-soul.png`（`记忆与 Soul`、空态 `还没有 Soul`）
- 其余页面：`shots-title-baseline/{before,after}-390-{index,machines,tasks-calendar,vault,settings}.png`

桌面 1440px：

- `shots-title-baseline/before-1440-memory-soul.png` / `after-1440-memory-soul.png`
- `shots-title-baseline/before-1440-mcp-skills.png` / `after-1440-mcp-skills.png`
- 其余页面同上模式 `{before,after}-1440-*.png`

原始测量数据：`shots-title-baseline/before-390.json`、`after-390.json`、`before-1440.json`、`after-1440.json`。

## 7. 未改动的 sans 界面混排名

`.record-name`（Agent 卡片）、`.manage-info-name`、`.device-name` 走界面 sans 栈（Inter + 系统中文黑体）。DESIGN §6.4 明确这些是操作信息、保持 sans，且它们不是衬线标题 class。实测它们的字体框基线差为 1–4px，本次不改字号以免界面中文整体缩小；如果后续要一并对齐，需要给 sans 栈引入同样的 local() 度量覆盖，属于另一项改动。

## 8. 验收

- `node scripts/check.mjs`：**通过**（CSS/JS 全部 ok，明暗主题 token 一致）。
- 390px 前后截图：见 §6。
- 基线差：24px 分区标题 10px → 0px；36px 桌面顶栏 15px → 0px；墨迹顶部差 −3/−4/−6px → −1/−2px。
- 桌面：无横向溢出，标题字号/行高与容器宽度不变。
- 修复提交：`4b344e7fb7b3e78571d80f1974d12b7dd9498ba7`
