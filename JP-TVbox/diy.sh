#!/bin/bash
set -euo pipefail

# Preserve the existing LAN address used by the JP-TVbox firmware.
sed -i 's/192\.168\.1\.1/192.168.50.2/g' package/base-files/files/bin/config_generate

# The ophub repository wraps the actual OpenWrt package in a nested
# luci-app-amlogic/ directory; move it to the expected package path.
git clone --depth=1 https://github.com/ophub/luci-app-amlogic.git package/luci-app-amlogic-source
mv package/luci-app-amlogic-source/luci-app-amlogic package/luci-app-amlogic
rm -rf package/luci-app-amlogic-source

# Add the required LuCI theme as a source package.
git clone --depth=1 https://github.com/jerrykuku/luci-theme-argon.git package/luci-theme-argon

# Nikki is a multi-package feed; install it through OpenWrt's feed manager.
grep -q '^src-git nikki ' feeds.conf.default || \
    echo 'src-git nikki https://github.com/nikkinikki-org/OpenWrt-nikki.git;main' >> feeds.conf.default
./scripts/feeds update nikki
./scripts/feeds install -a -p nikki

# Persist AdGuard Home configuration, query logs, statistics, and filter data
# on the router's writable root filesystem instead of the volatile /var path.
mkdir -p files/etc/config files/etc/uci-defaults
cat > files/etc/config/adguardhome <<'EOF'
config adguardhome 'config'
    option config_file '/root/AdGuardHome/AdGuardHome.yaml'
    option work_dir '/root/AdGuardHome'
    option user 'adguardhome'
    option group 'adguardhome'
    option verbose '0'
    option gc '0'
    option maxprocs '0'
    option memlimit '0'
EOF

# /root is private by default. Allow path traversal only, and keep the
# AdGuard Home data directory private under its unprivileged service account.
cat > files/etc/uci-defaults/00-adguardhome-storage <<'EOF'
#!/bin/sh
chmod 0711 /root
mkdir -p /root/AdGuardHome
chown adguardhome:adguardhome /root/AdGuardHome
chmod 0700 /root/AdGuardHome
EOF
chmod 0755 files/etc/uci-defaults/00-adguardhome-storage

# BusyBox tar in OpenWrt does not necessarily auto-detect gzip archives.
# Make the kernel updater explicitly decompress gzip before extracting tar.
KERNEL_UPDATE_SCRIPT="package/luci-app-amlogic/root/usr/share/amlogic/amlogic_check_kernel.sh"
if [[ -f "$KERNEL_UPDATE_SCRIPT" ]]; then
    sed -i 's/tar -xf /tar -xzf /g' "$KERNEL_UPDATE_SCRIPT"
    grep -Fq 'tar -xzf ${KERNEL_DOWNLOAD_PATH}/${kernel_file_name}.tar.gz' "$KERNEL_UPDATE_SCRIPT"
else
    echo "晶晨宝盒内核更新脚本不存在：$KERNEL_UPDATE_SCRIPT" >&2
    exit 1
fi
