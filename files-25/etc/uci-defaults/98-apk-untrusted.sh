#!/bin/sh
# 首次启动时开启固件"软件包"页面的未信任安装(等价 apk-untrusted-toggle.sh 的"开启"选项)
# 由 ImmortalWrt-ImageBuilder 的 25.x 工作流自动注入,幂等可重复执行
TARGET="/usr/libexec/package-manager-call"
[ -f "$TARGET" ] || exit 0
grep -q 'add --allow-untrusted' "$TARGET" || \
	sed -i 's/^[[:space:]]*action="add"$/                action="add --allow-untrusted"/' "$TARGET"
exit 0
