# YkingWrt

基于 [VIKINGYFY/immortalwrt](https://github.com/VIKINGYFY/immortalwrt/tree/owrt) 的 `owrt` 分支，通过 GitHub Actions 构建。这里保存构建工作流、配置和定制脚本，不包含上游源码及私有组网插件源码。

## 构建目标

| 平台 | 目标数 | 配置 |
| --- | ---: | --- |
| Qualcomm IPQ60xx（亚瑟、雅典娜等） | 18 | [Qualcomm-IPQ60XX.config](configs/Qualcomm-IPQ60XX.config) |
| Qualcomm IPQ807x | 16 | [Qualcomm-IPQ807X.config](configs/Qualcomm-IPQ807X.config) |
| MediaTek Filogic（360T7、百里等） | 50 | [MediaTek-Filogic.config](configs/MediaTek-Filogic.config) |

目标数来自配置文件，不代表所有机型已经通过刷机测试。请核对设备型号、硬件版本和分区布局。

## 插件与主题

- [通用配置](configs/General.config) 基于 [OpenWRT-CI 的 GENERAL.txt](https://github.com/VIKINGYFY/OpenWRT-CI/blob/2a135c9/Config/GENERAL.txt)。预装 HomeProxy、自动重启、磁盘管理、NATMapT、Samba4 和 UPnP，不引入 `luci-app-gecoosac`、`luci-app-wolultra`。
- 使用 [maofan](https://github.com/huladabang/luci-theme-maofan) 主题及仪表盘，保留 `wifiroam`、`luci-app-wifiroam` 和组网菜单。未沿用旧版额外的 Lucky、eMMC 健康插件。
- 使用上游自带的 router-tool、机型无线固件及雅典娜灯控。高通使用 `ATH11K_NSS_WIFI` 和 `kmod-nss-wifi-drv`，不再套用 LiBwrt 的 ECM 配置。
- 默认管理地址 `192.168.10.1`，主机名和无线名称前缀 `YkingWrt`。首次使用请立即更改无线密码并设置管理密码。

## 首次构建

1. 在本仓库 **Settings → Secrets and variables → Actions → Secrets** 添加 `ZW_MESH_TOKEN`，只授予 `1823774778/zwmesh` 的 Contents 读取权限。构建时单独检出 `main`，不要把令牌写入代码或日志。
2. 在 **Actions** 选择 `YkingWrt-Qualcomm`（`ipq60xx`、`ipq807x` 或 `all`）或 `YkingWrt-MediaTek`，点击 **Run workflow**。首次测试建议取消 `publish_release`，从本次运行的 Artifact 下载产物，保留 7 天。
3. 开启 `publish_release` 会发布固件和引导文件；固件中含组网程序。请先确认下载范围合适。`YkingWrt-Daily` 手动运行会构建并发布全部平台。要每天北京时间 04:00 自动构建并发布，在 Actions **Variables** 设置 `ENABLE_DAILY=true`。默认不自动发布。
4. `Cleanup Releases` 手动运行会按平台只保留最新发布。需要每日成功发布后自动清理时，另设 `ENABLE_CLEANUP=true`。

构建时根据 `CONFIG_FEED_*` 跳过禁用 feed 的包安装（包括存在递归 Kconfig 的 video feed），并在 `make defconfig` 后执行 [配置检查](scripts/check-config.sh)。发现 Kconfig 递归依赖、缺包、禁用项被选中或目标丢失即停止。实际使用的上游及插件版本见 Artifact 中的 `*.third-party-sources.txt`。

WDS 为单跳四地址桥接。主、子 AP 先通过有线配对，子 AP 使用普通 `br-lan` 和 DHCP 客户端，不启用桥 VLAN 或其他 STA。验证回程时请实测子 AP 下挂终端的 DHCP、双向通信和有线回切，不要只看在线状态。

## 来源

工作流和设备清单改编自 [KangWrt](https://github.com/1823774778/KangWrt)，通用配置、构建环境和软件包处理参考 [VIKINGYFY/OpenWRT-CI](https://github.com/VIKINGYFY/OpenWRT-CI)。本仓库脚本遵循 [MIT](LICENSE)，第三方软件各自遵循其原许可。
