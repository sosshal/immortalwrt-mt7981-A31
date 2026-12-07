#!/bin/bash

# 说明：
# 本脚本在运行前，feeds 已由 scripts/feeds update/install 全量拉取。
# 原则：只删除“确实要换成更新版本、且有可用替代源”的包；
#      官方 feed 里仍然可用、且被 .config 选中的包一律保留，避免依赖断裂。

# 1) 换成更新版本：Go 26（编译 mosdns v5 需要）
rm -rf feeds/packages/lang/golang
git clone --depth=1 -b 26.x https://github.com/sbwml/packages_lang_golang feeds/packages/lang/golang

# 2) mosdns：官方 feed 版本较旧，用 sbwml v5 覆盖
#    注意：v2ray-geoip / v2ray-geosite 由官方 feed 的 v2ray-geodata 提供，
#    必须保留 feeds/packages/net/v2ray-geodata，否则 luci-app-mosdns 装不上。
rm -rf feeds/packages/net/mosdns
mkdir -p package/new
git clone --depth=1 -b v5 https://github.com/sbwml/luci-app-mosdns package/new/mosdns

# 3) openlist2：official feed 里是旧版 luci-app-openlist，用新版替换
rm -rf feeds/luci/applications/luci-app-openlist
git clone --depth=1 -b main https://github.com/sbwml/luci-app-openlist2 package/new/openlist

# 4) adguardhome：原 MomoFlora 源已 404，换可用的 kongfl888 源
git clone --depth=1 -b master https://github.com/kongfl888/luci-app-adguardhome package/new/adguardhome

# 5) OpenAppFilter（luci-app-oaf）
git clone --depth=1 -b master https://github.com/destan19/OpenAppFilter package/new/OpenAppFilter

# 6) 主题：argon 用 sbwml 新版；原 design 源（MomoFlora/luci-theme-design）已 404，
#    不再引用它，保留 feed 自带的 luci-theme-bootstrap 作为默认兜底。
rm -rf feeds/luci/themes/luci-theme-argon
git clone --depth=1 -b openwrt-25.12 https://github.com/sbwml/luci-theme-argon package/new/luci-theme-argon

# 7) 说明：原配置里的 luci-app-ssr-plus / shadowsocks-libev / shadowsocksr-libev /
#    v2ray-core 依赖零灯 helloworld 仓库（已 404），且官方 24.10 feed 未提供这些老包。
#    强行引入会再次造成依赖断裂，故本次构建不纳入它们；defconfig 会自动忽略这些符号。
#    passwall（官方 feed 提供）、sing-box、xray-core、microsocks、geoview 等均保留，
#    功能可在固件编译成功后再按需增补。
