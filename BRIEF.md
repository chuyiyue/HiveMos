# 保险库邮箱按类型改造（SMTP / Resend 首批）

仓库 HiveMos，基线 main 6722d2b。只做这一件事：保险库「邮箱」从「邮箱＋可选 SMTP 组」改为「按类型展示字段」，首批类型 smtp 与 resend。完工必须本地提交（中文信息）并导出 bundle（见交付）。

## 现状（先读代码核对，不要凭简报猜）

- 表 `emails`（迁移 0011）：address/purpose/portal/note ＋ SMTP 组 smtp_host/smtp_port/smtp_security(ssl|starttls|none)/smtp_user/smtp_secret（信封密封，src/crypto.ts enc1:）
- 后端 src/vault.ts（EmailRow、resolveSmtp、emailPublic）、src/vault-http.ts（/api/vault/emails REST）、MCP 工具 vault emails create/update（src/tools.ts 或对应注册处，先找）
- 现行规则：SMTP 组任一字段填了就强制 host＋security 必填（smtpSecurityOf 抛「请选择加密方式」），user 空默认 address，secret 可空
- 前端 public/vault.js 的 emailFields()/openEmailDialog()：固定一组字段，SMTP 区是写死的

## 目标

### 数据与迁移

- 新迁移 `migrations/0078_email_types.sql`：`ALTER TABLE emails ADD COLUMN type TEXT NOT NULL DEFAULT 'smtp'`
- type 只允许 `smtp` / `resend`，非法值报错「邮箱类型不正确」
- Resend 的 API Key 复用现有密封列 smtp_secret 存储（同一把钥匙、同一信封），但 API 边缘按类型命名（见下）；smtp_* 配置列对 resend 行恒为空白

### 后端规则

- 公共字段不变：address 必填，其余（purpose/portal/note）可选，长度上限沿用
- type=smtp：SMTP 组**逐字段可选、缺省补齐、不再整组强制**——host 可单独填；security 空时默认 `ssl`；port 空按 security 默认（ssl 465 / starttls 587 / none 25）；user 空默认 address；secret 可空、编辑时空=不改。格式校验保留（端口范围、security 枚举、长度）。整组全空 = 未配置，存空白（与现状一致）
- type=resend：新增写入字段 `resend_api_key`（字符串，可空，最长沿用 SECRET_MAX；非空时密封存入 smtp_secret 列）；编辑时不传或空 = 不改。无其他专属字段
- 公开视图 emailPublic：新增 `type`；type=smtp 时照旧回 smtp_* ＋ smtp_secret_set；type=resend 时 smtp_* 回空白、另回 `resend_api_key_set: boolean`。列表与详情都不回明文（与现状一致）
- reveal 路径不改：按邮箱 id 取回密封值（smtp 是密码、resend 是 API Key），先写审计、fail-closed 不动
- REST 与 MCP 工具同一套校验：emails create/update 接受 `type` 与 `resend_api_key`；工具描述同步更新（说明 type 与两种类型的字段差异、必填放宽规则）；工具总数不变
- 编辑时切换 type：允许。切到 resend 时清掉 smtp_host/port/security/user（secret 列保留——它就是新类型的 Key 槽位，未重填则沿用）；切回 smtp 时 secret 列同样保留当密码槽位。此行为在代码注释里写清

### 前端（public/vault.js，必要时 pages.css 少量）

- 添加/编辑邮箱对话框顶部加类型分段选择 [SMTP | Resend]（复用站内既有分段/子页签组件与样式，不新造）
- 公共字段恒显：邮箱地址、用途、入口、备注
- SMTP 区（现有一组字段原样）：服务器、端口、加密方式、用户名、密码；占位文案把必填感去掉：用户名 placeholder 改「可空，默认与邮箱地址相同」、密码 placeholder「可空」；编辑时「留空表示不修改」提示保留
- Resend 区：只有一个字段「API Key」（type=password，编辑时留空不改），placeholder「re_ 开头，可空」
- 切换类型时只换下方区，公共字段已填内容不丢
- 邮箱列表行/详情按类型展示：加类型徽标（SMTP / Resend）；详情字段 smtp 显示服务器/端口/加密/用户名/密码行，resend 显示「API Key」行（复用现有 secret 展示/复制/reveal 组件，标签随类型）
- 文案口径：简体中文、末句无句号；手机端分段等分全宽不换行；先画壳后填数据

### 验收（自己跑完再交）

- `node scripts/check.mjs` 全过
- 新增自测脚本 `scripts/vault-email-vectors.mjs`（参照 scripts/vault-guide-vectors.mjs 的驱动方式）覆盖：①只填地址建 smtp 成功且 SMTP 组为空白 ②smtp 只填 host，security/port/user 自动补齐 ③建 resend 带 Key：列表不回明文、resend_api_key_set=true、reveal 经审计取回 Key ④resend 不填 Key 可建、set=false ⑤编辑切换 type 后字段按上文规则 ⑥老行（无 type）读出 type=smtp 且原 SMTP 数据不丢。全过才算完
- 本地 D1 应用迁移 0078 成功（wrangler d1 migrations apply --local，用仓库现有本地配置办法）

### 交付

- 分支 `task/vault-email-types`，本地提交，工作区干净
- 导出：`git bundle create /data/workspace/vault-email.bundle task/vault-email-types`
- 回报：提交哈希、自测结果、与简报的偏差及原因。不要部署、不要动 daybook/notebox、不要碰其他页签与其他模块
