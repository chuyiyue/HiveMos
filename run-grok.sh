#!/bin/bash
cd /data/workspace/HiveMos-pull || exit 1
exec /data/home/.grok/bin/grok --single '读当前目录 BRIEF.md 并严格按简报完整实现 MiSub 自动拉取下放到各连接控制（默认关），跑完简报里全部验收、本地提交、导出 bundle 到 /data/workspace/misub-autopull.bundle，最后输出提交哈希与各项验收结果数字' --always-approve
