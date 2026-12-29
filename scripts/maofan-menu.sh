#!/bin/bash
set -eu
maofan_dir=package/maofan
# maofan 主题菜单图标：把「组网」(admin/mesh) 从默认四宫格换成
# 三节点方形网状图标，与菜单里其它线性图标保持同一风格。
if ! python3 - "$maofan_dir/luci-theme-maofan/htdocs/luci-static/maofan/theme.js" <<'PY'
import sys

path = sys.argv[1]
mesh = (
    "M10.3 2.8H13.7A1.4 1.4 0 0 1 15.1 4.2V7.6A1.4 1.4 0 0 1 13.7 9H10.3"
    "A1.4 1.4 0 0 1 8.9 7.6V4.2A1.4 1.4 0 0 1 10.3 2.8Z "
    "M3.3 15H6.7A1.4 1.4 0 0 1 8.1 16.4V19.8A1.4 1.4 0 0 1 6.7 21.2H3.3"
    "A1.4 1.4 0 0 1 1.9 19.8V16.4A1.4 1.4 0 0 1 3.3 15Z "
    "M17.3 15H20.7A1.4 1.4 0 0 1 22.1 16.4V19.8A1.4 1.4 0 0 1 20.7 21.2H17.3"
    "A1.4 1.4 0 0 1 15.9 19.8V16.4A1.4 1.4 0 0 1 17.3 15Z "
    "M10.9 9L7 15M13.1 9L17 15M8.1 18.1H15.9"
)
anchors = [
    (
        "\t\tgeneric: 'M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z'",
        "\t\tgeneric: 'M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z',\n"
        "\t\tmesh: '" + mesh + "'",
    ),
    (
        "\t\treturn ['status', 'system', 'services', 'network', 'nas', 'vpn', 'store'].find(function(k) {",
        "\t\treturn ['status', 'system', 'services', 'network', 'nas', 'vpn', 'store', 'mesh'].find(function(k) {",
    ),
]
with open(path, encoding="utf-8") as handle:
    text = handle.read()
for anchor, replacement in anchors:
    count = text.count(anchor)
    if count != 1:
        sys.exit("maofan menu icon anchor matched %d times, expected exactly 1" % count)
    text = text.replace(anchor, replacement, 1)
with open(path, "w", encoding="utf-8", newline="") as handle:
    handle.write(text)
PY
then
  echo "未找到 maofan 的菜单图标位置，跳过组网图标。"
fi

# 给 theme.js 的版本串加后缀，避免浏览器继续使用缓存里的旧图标表。
maofan_footer="$maofan_dir/luci-theme-maofan/ucode/template/themes/maofan/footer.ut"
if [ -f "$maofan_footer" ] && ! grep -q 'theme\.js?v=[^"]*-mesh' "$maofan_footer"; then
  sed -i -E 's#(theme\.js\?v=[^"]*)"#\1-mesh"#' "$maofan_footer"
fi
