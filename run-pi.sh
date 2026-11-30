#!/bin/bash
cd /data/workspace/HiveMos-email || exit 1
exec /data/home/.pi/agent/bin/pi -p '读当前目录 BRIEF.md 并严格按简报完整实现保险库邮箱按类型改造（迁移0078、后端、前端、自测脚本），跑完验收、本地提交、导出 bundle 到 /data/workspace/vault-email.bundle，最后输出提交哈希与自测结果' --model ark-plan/deepseek-v4.1-flash
