#!/usr/bin/env bash
# Run from the ImmortalWrt tree after installing feeds.
set -euo pipefail
root=${GITHUB_WORKSPACE:?missing workspace}
test -f package/base-files/files/bin/config_generate
test -f feeds/luci/luci.mk
test -f package/viking/luci-app-router-tool/Makefile
test -f "$root/zwmesh/wifiroam/Makefile"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
report=$PWD/third-party-sources.txt
printf 'Source\tCommit\n' > "$report"
record() {
    local rev
    rev=$(git -C "$2" rev-parse HEAD)
    printf '%s\t%s\n' "$1" "$rev" >> "$report"
}
fetch() {
    local repo=$1 branch=$2 dest=$3 attempt
    for attempt in 1 2 3; do
        if git clone --depth 1 -q --single-branch -b "$branch" "https://github.com/$repo.git" "$dest"; then
            record "$repo" "$dest"
            return 0
        fi
        sleep $((attempt * 3))
    done
    echo "Unable to fetch $repo" >&2
    return 1
}

# Replace only installed feed links. Keep the rest of the upstream feeds intact.
install_pkg() {
    local src=$1 name=${1##*/} link
    test -f "$src/Makefile" || { echo "Missing $name/Makefile" >&2; return 1; }
    for link in package/feeds/*/"$name"; do
        if [[ -L $link ]]; then unlink "$link"; fi
    done
    test ! -e "package/$name"
    cp -R "$src" package/
}

record immortalwrt .
record zwmesh "$root/zwmesh"
install_pkg "$root/zwmesh/wifiroam"
install_pkg "$root/zwmesh/luci-app-wifiroam"

# Use the matching frontends and backends from OpenWRT-CI, not the whole repo.
fetch VIKINGYFY/packages main "$tmp/viking"
for pkg in luci-app-homeproxy sing-box luci-app-upnp miniupnpd luci-app-diskmanager; do
    install_pkg "$tmp/viking/$pkg"
done
mkdir "$tmp/export"
for repo in openwrt-natmapt openwrt-stuntman luci-app-natmapt; do
    fetch "muink/$repo" master "$tmp/$repo"
    git -C "$tmp/$repo" archive HEAD --prefix="${repo#openwrt-}/" | tar -x -C "$tmp/export"
    install_pkg "$tmp/export/${repo#openwrt-}"
done
sed -i 's|admin/network|admin/services|g' package/luci-app-natmapt/root/usr/share/luci/menu.d/luci-app-natmap.json

fetch huladabang/luci-theme-maofan main "$tmp/theme"
cp -R "$tmp/theme/packages" package/maofan
for pkg in luci-theme-maofan luci-app-maofan maofan-data maofan-stun; do
    test -f "package/maofan/$pkg/Makefile"
done
find feeds/luci/collections -name Makefile -exec sed -i '/attendedsysupgrade/d;s/luci-theme-bootstrap/luci-theme-maofan/g' {} +
bash "$root/scripts/maofan-menu.sh"
cp -R "$root/files/." package/base-files/files/

# wifi-scripts reads the factory settings from the upstream router-tool package.
sed -i -e 's/192\.168\.[0-9]*\.[0-9]*/192.168.10.1/g' -e "s/hostname='.*'/hostname='YkingWrt'/g" package/base-files/files/bin/config_generate
sed -i "s/option ssid ''/option ssid 'YkingWrt'/;s/option key ''/option key '12345678'/" package/viking/luci-app-router-tool/root/etc/config/router-tool
find feeds/luci/modules/luci-mod-system -name flash.js -exec sed -i 's/192\.168\.[0-9]*\.[0-9]*/192.168.10.1/g' {} +
sed -i '/package.mk/a CONFIGURE_ARGS += --without-tpm2' feeds/packages/libs/gnutls/Makefile
bash "$root/scripts/rust-helpers.sh"
bash "$root/.github/scripts/prepare-i2c-tools.sh"
