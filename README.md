# JP-TVbox ImmortalWrt Builder

GitHub Actions project for building an ImmortalWrt ARMv8 root filesystem and packaging it for the Rockchip RK3566 JP-TVbox.

## Build target

- Board: JP-TVbox (RK3566), Ophub board code `jp-tvbox`
- Source: ImmortalWrt `v25.12.2` by default
- Kernel: Ophub/Flippy `rk35xx` series, automatically selecting the latest compatible release
- Required LuCI packages: Crystal Box (`luci-app-amlogic`) and Nikki (`luci-app-nikki`)
- DNS filtering: AdGuardHome (`adguardhome`) with its LuCI management page (`luci-app-adguardhome`)
- Theme: Argon (`luci-theme-argon`)
- Default LAN address: `192.168.50.2`

The root filesystem uses the `armsr/armv8` Generic EFI target. Ophub's `amlogic-s9xxx-openwrt` GitHub Action packages it with the RK3566 JP-TVbox device profile and Ophub kernel resources.

## Start a build

1. Open **Actions → Build JP-TVbox ImmortalWrt → Run workflow**.
2. The source branch defaults to `v25.12.2`; you can select another ImmortalWrt branch when running the workflow.
3. When the run completes, download the firmware image and checksum files from the generated Release.

The build is manual-only. It does not write firmware to a device or initiate a router reboot.

## Kernel updater compatibility fix

The build script patches the Crystal Box kernel updater to use `tar -xzf` for its `.tar.gz` kernel archive. This avoids relying on BusyBox tar's optional compression auto-detection and preserves the normal SHA256 verification and update flow.

## Configuration

- `JP-TVbox/.config`: generic ARMv8 root filesystem target and selected packages, including AdGuardHome and its LuCI page, Crystal Box, Nikki, and Argon.
- `JP-TVbox/diy.sh`: adds the Crystal Box, Nikki, and Argon source packages and applies the gzip extraction fix. AdGuardHome is sourced from the ImmortalWrt 25.12 feeds installed by the workflow.
- `.github/workflows/build.yml`: builds ImmortalWrt, packages the root filesystem with Ophub for JP-TVbox, and publishes the image.

## Upstream references

- [Ophub OpenWrt build guide](https://github.com/ophub/amlogic-s9xxx-openwrt/blob/main/documents/README.cn.md)
- [ophub/amlogic-s9xxx-openwrt](https://github.com/ophub/amlogic-s9xxx-openwrt)
- [OpenWrt-nikki](https://github.com/nikkinikki-org/OpenWrt-nikki)
- [luci-theme-argon](https://github.com/jerrykuku/luci-theme-argon)
