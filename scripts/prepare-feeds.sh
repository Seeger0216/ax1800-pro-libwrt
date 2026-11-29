#!/usr/bin/env bash
# ==============================================================================
# 注入额外插件源 (PassWall2 + MosDNS v5) 并清理 feeds/packages 中的同名旧包冲突
# ==============================================================================
set -euo pipefail

echo ">>> 追加 PassWall2 与 MosDNS v5 软件源到 feeds.conf.default"
cat >> feeds.conf.default <<'EOF'
src-git passwall_packages https://github.com/Openwrt-Passwall/openwrt-passwall-packages.git;main
src-git passwall2 https://github.com/Openwrt-Passwall/openwrt-passwall2.git;main
src-git mosdns https://github.com/sbwml/luci-app-mosdns.git;v5
EOF

echo ">>> 更新所有软件源"
./scripts/feeds update -a

echo ">>> 移除官方 packages/luci 源中与 PassWall2 / MosDNS v5 冲突的旧版本包"
rm -rf feeds/packages/net/mosdns
rm -rf feeds/packages/net/v2ray-geodata
rm -rf feeds/packages/net/sing-box
rm -rf feeds/packages/net/chinadns-ng
rm -rf feeds/packages/net/geoview
rm -rf feeds/luci/applications/luci-app-mosdns
rm -rf feeds/luci/applications/luci-app-passwall2

echo ">>> 安装所有软件源索引"
./scripts/feeds install -a
