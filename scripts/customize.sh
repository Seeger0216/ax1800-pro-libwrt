#!/usr/bin/env bash
# ==============================================================================
# 固件首次启动默认参数微调 (避免与移动光猫 192.168.1.1 冲突 + 预设中文/时区/Argon)
# ==============================================================================
set -euo pipefail

USE_LZMA_KERNEL="${USE_LZMA_KERNEL:-false}"

# 1. 可选：将 jdcloud_re-ss-01 内核从 gzip 切换为 lzma 压缩 (若 6MB 空间紧张时启用)
#    已实锤路由器上的 uboot2.0 (2024.05.10) 原生支持 gzip 与 lzma 两种内核解压
if [ "$USE_LZMA_KERNEL" = "true" ]; then
  echo ">>> 启用 FitImageLzma 内核压缩，显著降低 0:HLOS (6MB) 占用"
  sed -i '/define Device\/jdcloud_re-ss-01/,/endef/ s|\$(call Device/FitImage)|$(call Device/FitImageLzma)|' \
    target/linux/qualcommax/image/ipq60xx.mk
  grep -A 10 'define Device/jdcloud_re-ss-01' target/linux/qualcommax/image/ipq60xx.mk
fi

# 2. 注入首次开机自动初始化脚本 (仅首次刷机生效，后续修改配置不会被覆盖)
mkdir -p files/etc/uci-defaults
cat > files/etc/uci-defaults/99-arthur-custom <<'EOF'
#!/bin/sh

# 将默认 LAN 网段设为 192.168.10.1，彻底避开移动光猫 192.168.1.1 冲突
uci set network.lan.ipaddr='192.168.10.1'
uci commit network

# 时区设为上海，主机名设为 JDC-Arthur
uci set system.@system[0].hostname='JDC-Arthur'
uci set system.@system[0].timezone='CST-8'
uci set system.@system[0].zonename='Asia/Shanghai'
uci commit system

# 默认 LuCI 中文界面 + Argon 主题
uci set luci.main.lang='zh_cn'
if [ -d /www/luci-static/argon ]; then
  uci set luci.main.mediaurlbase='/luci-static/argon'
  uci set luci.themes.Argon='/luci-static/argon'
fi
uci commit luci

# 启用 ZRAM 压缩内存交换 (512MB 内存防 OOM)
if [ -f /etc/init.d/zram ]; then
  /etc/init.d/zram enable
fi

exit 0
EOF
chmod +x files/etc/uci-defaults/99-arthur-custom
