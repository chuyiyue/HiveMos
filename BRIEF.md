# 简报：MiSub 自动拉取下放到各连接自己的控制（默认关，端点自设）

仓库 HiveMos，基线 main d593d93。在新 worktree 里从该提交开分支 `task/misub-autopull-grok` 开发。

## 背景与裁定

- 代理页签 MiSub 节点落库（src/misub-store.ts）已上线仓库：每小时 cron 的 `runMisubSweep` 按连接的 `auto_interval_hours` 自动拉取订阅节点，间隔存在连接对象上（POST/PATCH /api/misub/connections 接受 `auto_interval_hours`），编辑连接表单已有「自动拉取间隔（小时）」输入，订阅级另有 `interval_hours` 覆盖（NULL 跟随连接、0 永不）。
- 问题：**未设置间隔时回退默认 6 小时 = 自动拉取默认开**（src 与 public/machines.js 里 `== null ? 6` 的回退），且 sweep 绕过功能设置的全局门控——用户没在任何地方明确开启过，新连接也会被自动拉。
- Roye 裁定（原话）：「自动拉取下发给各个外部端点控制部分吧，例如云主机服务商管理面板」——即自动拉取的开关与频率只由**每个连接自己控制部分**里的设置决定（就像云主机服务商管理面板里每个服务商连接自带配置），没在该连接上明确开启就不许自动出站。

## 要改的（最小改动，不推翻落库设计）

1. **默认关**：连接的 `auto_interval_hours` 未设置（null/undefined/缺失）时，有效值一律为 0（关闭），全仓清除「回退 6」的逻辑（后端 sweep、状态计算 fetchState/nextAuto、misub-http 读写默认、前端 machines.js 的显示与表单默认）。已存了明确数值的连接保持原值不动。
2. **sweep 只拉已开启的**：`runMisubSweep` 对有效间隔为 0 的连接零出站（连列表请求都不发）；间隔 > 0 且到期才拉，子请求预算与「失败只记状态、不覆盖旧数据」等现有行为不变。订阅级覆盖语义不变（NULL 跟随连接的有效值、0 永不）。
3. **端点控制部分呈现**：编辑连接表单里间隔字段保留，默认值改为 0，并在字段旁用一行小字说明「0 或留空 = 关闭自动拉取，只在手动刷新时更新」（文案最后一句句尾不加句号，全站文案规范）；连接详情/列表的「自动拉取」状态在有效值为 0 时显示「关闭」。不新增全局开关、不改功能设置页。
4. **注释对齐**：src/index.ts 与 misub-store.ts 里关于「绕过全局门控」的注释改成现行口径——自动拉取只认每个连接自己的设置，未开启即无自动出站；手动刷新与保存时拉取不受影响。

## 不许动

- 迁移 0078_misub_store 的表结构、落库/脱敏/reveal 审计路径、MiSub 多连接 CRUD 与查看器行为
- 功能设置全局 sweep（cronSweepDue 那条）本身
- 保险库/邮箱/防填充等其他模块

## 验收（必须自跑并在回报里给出结果）

- `node scripts/check.mjs` 通过
- `node scripts/misub-nodes-vectors.mjs` 原 28 项全过
- 新增 sweep 级向量（可扩在同一脚本或新脚本）：用可计数的假 fetch 验证——①连接未设间隔：sweep 出站 0 次；②间隔 6 且已到期：只拉该连接；③间隔 6 未到期：0 次；④订阅级 interval_hours=0 的订阅不被拉、其余正常
- `node scripts/vault-email-vectors.mjs` 48 项仍过（防误伤）

## 交付

本地提交（中文信息）、工作区干净，导出 bundle 到 /data/workspace/misub-autopull.bundle。**不部署、不推 GitHub**。回报：提交哈希、改动文件清单、各项验收结果数字。
