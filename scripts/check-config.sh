#!/usr/bin/env bash
# Check the resolved Kconfig, not just the requested settings.
set -euo pipefail
failed=0
require() {
    if ! grep -Fxq "$1=y" .config; then
        echo "::error::Missing firmware option: $1=y"
        failed=1
    fi
}
for pkg in luci-app-{autoreboot,diskmanager,homeproxy,natmapt,samba4,upnp,router-tool,wifiroam,maofan} \
    luci-mod-network \
    luci-theme-maofan maofan-data maofan-stun wifiroam kmod-nft-bridge wpad-openssl openssh-sftp-server; do
    require "CONFIG_PACKAGE_$pkg"
done
if ! grep -Fxq 'CONFIG_PACKAGE_luci-app-router-tool=y' .config; then
    echo "Resolved LuCI options:"
    grep -E '^CONFIG_PACKAGE_(luci|luci-light|luci-mod-admin-full|luci-mod-network|luci-app-router-tool)=' .config || true
    if ! grep -Eq '^[[:space:]]*(menu)?config PACKAGE_luci-app-router-tool[[:space:]]*$' tmp/.config-package.in; then
        echo "Kconfig symbol PACKAGE_luci-app-router-tool was not generated."
        find package -path '*/luci-app-router-tool/Makefile' -print
        grep -n -e 'luci-app-router-tool' -e 'viking/luci-app-' tmp/.packageinfo | head -40 || true
        make -s -C package/viking/luci-app-router-tool TOPDIR="$PWD" DUMP=1 V=s 2>&1 | head -60 || true
    else
        sed -nE '/^[[:space:]]*(menu)?config PACKAGE_luci-app-router-tool[[:space:]]*$/,/^$/p' tmp/.config-package.in
    fi
fi
require CONFIG_DROPBEAR_SFTPSERVER
require CONFIG_WIFI_SCRIPTS_UCODE
if grep -q '^CONFIG_TARGET_qualcommax=y$' "$1"; then
    require CONFIG_ATH11K_NSS_WIFI
    require CONFIG_PACKAGE_kmod-nss-wifi-drv
fi
while IFS= read -r opt; do
    require "${opt%=y}"
done < <(grep '^CONFIG_TARGET_DEVICE_.*=y$' "$1")
if grep -E '^CONFIG_PACKAGE_(luci-app-(gecoosac|wolultra)|gecoosac)=(y|m)$' .config; then
    echo '::error::Excluded package was enabled'
    failed=1
fi
exit "$failed"
