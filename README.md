# Surface 2 Linux (resurface2)

![Platform: Microsoft Surface 2 | Tegra 4](https://img.shields.io/badge/platform-Surface%202%20%7C%20Tegra%204-2563eb?style=flat-square)
![Kernel: 5.17 · grate-linux](https://img.shields.io/badge/kernel-5.17%20%C2%B7%20grate--linux-0f766e?style=flat-square)
![Boot: UEFI + eMMC dual-boot](https://img.shields.io/badge/boot-UEFI%20%2B%20dual--boot-d97706?style=flat-square)
![License: MIT](https://img.shields.io/badge/license-MIT-111827?style=flat-square)

![Surface 2 Linux boot and install flow](docs/boot-flow.svg)

Working build notes, configs and scripts for running Linux on the Microsoft
Surface 2 (NVIDIA Tegra 4 / T114, ARM32).

This repo records the eMMC + Windows RT dual-boot setup that was deployed:
Arch Linux ARM on internal eMMC partition `p5`, a 5.17 kernel from
`grate-linux`, and a custom initramfs installer that pulls the rootfs image over
WiFi from a local HTTP server.

It also carries a snapshot of the `surface-rt2-linux` build system (USB boot +
SD card rootfs) under `rt2-linux/`.

## Status

| Area | Status | Notes |
|---|---|---|
| Boot chain | Working | `EfiFileChainloader` -> `boot.efi` from the eMMC ESP; hold Volume Down for USB recovery |
| eMMC install | Working | Installer initramfs pulls `rootfs.img.gz` over WiFi and writes `/dev/mmcblk0p5` |
| Dual boot | Working | Windows RT BCD entry created with `setup-dualboot2.cmd` |
| WiFi | Working | Marvell SD8797 via `mwifiex_sdio` (`mlan0`) with the `mrvl/` firmware |
| Display | Working (caveat) | 1080p via simplefb/sysfb; `DRM_TEGRA` stays disabled; a rare black screen is fixed by a power cycle |
| Touch / audio / battery | Supported | `atmel_mxt_ts`, WM8962 audio and SBS battery drivers enabled; battery metrics helper in `scripts/` |
| GPU 3D / camera | Not supported | `DRM_TEGRA` disabled for display stability; camera sensor not supported yet |

## What is in this repo

| Path | Contents |
|---|---|
| `kernel/` | `config.v14.keep`, config fragments (`extra*.fragment`) and `build-v15.sh` for the runtime kernel (`grate-linux` commit `21d89a4d5`) |
| `initramfs/` | Custom eMMC installer `init`, WiFi/DHCP config, boot files (`boot.efi`, DTB, `cmdline.txt`, EfiFileChainloader, `bcd`, `test.efi`) and Marvell firmware |
| `firmware/` | Marvell SD8797 WiFi firmware (`sd8797.zip` + unpacked `mrvl/`) |
| `scripts/` | Rootfs prep helpers (`config.sh`, `stage.sh`, `addfw.sh`), dual-boot Windows script, battery metrics and Pulse kiosk helper |
| `rootfs-overlay/` | Files to copy into the Arch Linux ARM rootfs (`wifi-dhcp.service`, WiFi config example) |
| `rt2-linux/` | Snapshot of the `surface-rt2-linux` repo/DTS/build scripts (USB boot + SD card rootfs flow) |
| `docs/boot-flow.svg` | Boot chain and eMMC installer flow diagram |
| `LICENSE` | MIT license for repo scripts, configs and docs |

## What is NOT in this repo (big files and external downloads)

GitHub rejects files over 100 MB and these are all regenerable. Links verified
2026-12-26:

| File / artifact | Size | Where to get it |
|---|---:|---|
| Linux kernel source (`grate-linux`) | ~1.8 GB working tree | https://github.com/Open-Surface-RT/grate-linux (commit `21d89a4d51a7a7ff4000502d31417ae323c2c61c`) |
| Arch Linux ARM armv7 rootfs tarball | ~500 MB download | http://os.archlinuxarm.org/os/ArchLinuxARM-armv7-latest.tar.gz (mirror: https://archlinuxarm.org/os/ArchLinuxARM-armv7-latest.tar.gz) |
| Prebuilt boot files + 5.17 kernel | 8.2 MB | https://files.open-rt.party/Linux/Other/surface-2-bootfiles%2Bkernel.zip |
| `resizepart-emmc.zip` (creates Linux p5) | 175 MB | https://files.open-rt.party/Linux/Other/surface-2-linux-resizepart-emmc.zip |
| `surface-2-linux-maintenance-wifi.zip` | 169 MB | https://files.open-rt.party/Linux/Other/surface-2-linux-maintenance-wifi.zip |
| `sd8797_firmware.zip` | 364 KB | https://files.open-rt.party/Linux/Other/sd8797_firmware.zip (also included in `firmware/`) |
| `EfiFileChainloader.efi` (fixes 7-min boot delay) | 10 KB | https://github.com/Open-Surface-RT/EfiApps/releases/download/v1.0.0/EfiFileChainloader.efi (also included) |
| Raspberry Pi OS Lite armhf (for the `rt2-linux/` SD-card flow) | ~1.3 GB | https://downloads.raspberrypi.com/raspios_lite_armhf/images/raspios_lite_armhf-2024-11-19/2024-11-19-raspios-bookworm-armhf-lite.img.xz |
| Generated `rootfs.img.gz` (~3.1 GB uncompressed) | ~477 MB | Build from Arch Linux ARM tarball using the steps below |
| Generated kernel `zImage` / `boot-runtime.efi` / `boot-installer.efi` | 8-21 MB | Build from `grate-linux` using `kernel/` configs below |
| Generated `modout/` kernel modules (~8 MB zip) | ~8 MB | Built by `make modules_install` below |

Notes:
- The old `surface-rt2-linux` GitHub URL in `rt2-linux/README.md` now returns 404.
  The copy in `rt2-linux/` is the authoritative snapshot of that base.
- `rt2-linux/README.md` and `rt2-linux/dts/tegra114-surface2.dts` are upstream
  snapshot docs; use this top-level README for the eMMC/Arch build.

## External references

- Andrew Lee's Surface 2 Linux guide: https://www.andrewjameslee.com/2025/03/running-linux-on-microsoft-surface-2-rt.html
- Open Surface RT community wiki: https://open-rt.gitbook.io/open-surfacert
- Open-RT file hosting: https://files.open-rt.party/Linux/Other/
- `grate-linux` kernel: https://github.com/Open-Surface-RT/grate-linux
- Open-RT EfiApps: https://github.com/Open-Surface-RT/EfiApps
- Open-RT Discord: https://discord.gg/VW75GmWa95

## Prerequisites

- Jailbroken Surface 2 with Secure Boot disabled (GoldenKeys + Yahallo).
- eMMC partitioned with `resizepart-emmc.zip` (Windows shrunk to p2, ESP p1
  kept, Linux rootfs partition `p5` created, ~3.1 GB).
- Linux host with:
  - kernel build tools: `build-essential git bc bison flex libssl-dev libelf-dev libncurses-dev device-tree-compiler gcc-arm-linux-gnueabihf`
  - image/packaging tools: `cpio rsync xz-utils zip unzip gzip dosfstools e2fsprogs parted kpartx fdisk file wget curl kmod`
  - optional `qemu-user-static` + `arch-chroot` to run pacman/chpasswd inside the
    ARM rootfs image on an x86 host.
- Alternatively use the build container from `rt2-linux/Dockerfile`:
  ```sh
  docker build -t surface2-build rt2-linux
  docker run --rm -it --entrypoint bash -v "$PWD:/repo" -w /repo surface2-build
  ```
  It already has the ARM cross compiler, dtc, image tools and fs tools.

The helper scripts accept `S2_DIR` (default: repo root) and `S2_ROOT` (default:
`/mnt/s2root`). The kernel build script uses `/work/...` paths from the original
build container; adapt them to your own build directory.

## 1. Build the kernel, modules and DTB

Runtime kernel (no embedded initramfs; reads `cmdline.txt` via
`CONFIG_CMDLINE_FROM_FILE=y`):

```sh
cd /path/to/resurface2
git clone https://github.com/Open-Surface-RT/grate-linux.git
cd grate-linux
git checkout 21d89a4d51a7a7ff4000502d31417ae323c2c61c
export ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf-

cp ../kernel/config.v14.keep .config
make olddefconfig
make -j"$(nproc)" zImage modules
cp arch/arm/boot/zImage ../boot-runtime.efi

make modules_install INSTALL_MOD_PATH="$PWD/../modout"
KREL=$(cat include/config/kernel.release)
echo "Built kernel release: $KREL"
```

`kernel/config.v14.keep` is the saved runtime config; the `extra*.fragment`
files document the added options (TUN, overlayfs, bridge/veth, netfilter/NAT,
cgroups, NTFS/VFAT). `kernel/build-v15.sh` is the original build script; it
expects the repo mounted at `/work` and outputs `/work/boot-runtime-v15.efi`
and `/work/modout-v15`. Adapt the paths if running on the host.

The device tree blob `initramfs/bootfiles/tegra114-microsoft-surface-2.dtb` is
included as a known-good prebuilt file. To rebuild a DTB from the custom DTS,
use the `rt2-linux` Docker flow or:

```sh
cp rt2-linux/dts/tegra114-surface2.dts arch/arm/boot/dts/tegra114-surface2.dts
make tegra114-surface2.dtb
cp arch/arm/boot/dts/tegra114-surface2.dtb /path/to/resurface2/tegra114-microsoft-surface-2.dtb
```

Keep the filename matching `dtb=` in `cmdline.txt` /
`initramfs/bootfiles/cmdline.txt` (`tegra114-microsoft-surface-2.dtb`).

## 2. Build the Arch Linux ARM rootfs image

The installer expects `rootfs.img.gz` to decompress to a ~3.1 GB ext4 image that
fits eMMC `p5` (`mmcblk0p5`).

```sh
cd /path/to/resurface2
wget http://os.archlinuxarm.org/os/ArchLinuxARM-armv7-latest.tar.gz

truncate -s 3100M rootfs.img
mkfs.ext4 -F -L S2ROOT rootfs.img
sudo mkdir -p /mnt/s2root
sudo mount -o loop rootfs.img /mnt/s2root
sudo tar -xpf ArchLinuxARM-armv7-latest.tar.gz -C /mnt/s2root

KREL=$(ls modout/lib/modules | head -1)   # or the KREL printed in step 1
sudo cp -a modout/lib/modules/"$KREL" /mnt/s2root/lib/modules/
sudo depmod -b /mnt/s2root "$KREL"

# WiFi firmware
sudo mkdir -p /mnt/s2root/usr/lib/firmware/mrvl
sudo cp firmware/mrvl/*.bin /mnt/s2root/usr/lib/firmware/mrvl/

# Rootfs overlay and runtime helpers
sudo cp rootfs-overlay/etc/systemd/system/wifi-dhcp.service /mnt/s2root/etc/systemd/system/
sudo cp rootfs-overlay/etc/wpa_supplicant-mlan0.conf.example /mnt/s2root/etc/wpa_supplicant/wpa_supplicant-mlan0.conf
sudo ln -sf /usr/lib/systemd/system/wpa_supplicant@.service /mnt/s2root/etc/systemd/system/multi-user.target.wants/wpa_supplicant@mlan0.service
sudo ln -sf ../wifi-dhcp.service /mnt/s2root/etc/systemd/system/multi-user.target.wants/wifi-dhcp.service
# Edit SSID/PSK/country in /mnt/s2root/etc/wpa_supplicant/wpa_supplicant-mlan0.conf
```

Packages needed inside the rootfs (install via `arch-chroot` with
`qemu-user-static` on the host, or after first boot):
`openssh wpa_supplicant dhcpcd iw` (and `node_exporter` if you use
`scripts/battery-metrics.sh`, plus `gtk3 webkit2gtk-4.1` for
`scripts/pulse-kiosk.py`).

```sh
sudo arch-chroot /mnt/s2root /bin/bash
# inside the chroot:
pacman -Syu --noconfirm
pacman -S --noconfirm openssh wpa_supplicant dhcpcd iw node_exporter
systemctl enable sshd wpa_supplicant@mlan0 wifi-dhcp
passwd root      # Arch ARM tarball default is root/root; change it
exit
```

Or run `scripts/config.sh` to apply the default rootfs tweaks (sshd, hostname
`surface2`, DNS, `FIRST-BOOT.txt`). It expects the image mounted at
`/mnt/s2root`; set `S2_ROOT` to change it.

```sh
sudo S2_ROOT=/mnt/s2root bash scripts/config.sh
```

`scripts/stage.sh` copies modules from an extracted `mods.zip` into the rootfs
and `scripts/addfw.sh` installs the WiFi firmware from `firmware/sd8797.zip`.
Both use `S2_DIR` and `S2_ROOT` environment overrides. To use `stage.sh`, zip
the installed modules as
`cd modout/lib/modules && zip -r ../../mods.zip "$KREL"`.

Then unmount and compress for the installer:

```sh
sudo umount /mnt/s2root
gzip -c rootfs.img > rootfs.img.gz
ls -l rootfs.img.gz
```

Serve `rootfs.img.gz` over HTTP where the Surface 2 can reach it, by default
`http://192.168.1.10:8160/rootfs.img.gz` (placeholder IP, edit for your LAN).
The installer checks the compressed size is > 400,000,000 bytes; if your
rebuilt image compresses smaller than that, lower the threshold in
`initramfs/init`. If your host/IP/URL differs, update the
`rootfs.img.gz` URL, ping target and WiFi config in `initramfs/init` and
`initramfs/etc/wpa_supplicant/wpa_supplicant-mlan0.conf`.

## 3. Assemble the installer initramfs

`initramfs/` in git contains the text/config/boot files, not the ARM binaries
(GitHub-friendly). A complete installer initramfs needs:

- `initramfs/init` (provided)
- `/bin/busybox` static ARM (armhf) binary and applet symlinks for every command
  used by `init`: `sh mount umount mkdir ls cat cp sync sleep insmod ifconfig
  udhcpc ping wget wc gzip dd hexdump blkid poweroff` (Debian armhf
  `busybox-static` package or any static ARMv7 busybox works)
- `/usr/bin/wpa_supplicant` armhf binary plus its shared libraries
  (`/lib/ld-linux-armhf.so.3` and libs in `/lib` or `/usr/lib`; `init` sets
  `LD_LIBRARY_PATH=/lib/arm-linux-gnueabihf:/lib:/usr/lib`). Copying these from an
  armhf Debian/Raspberry Pi OS or Arch Linux ARM rootfs is sufficient.
- `/etc/wpa_supplicant/wpa_supplicant-mlan0.conf` with your real WiFi SSID/PSK
  (copy `initramfs/etc/wpa_supplicant/wpa_supplicant-mlan0.conf.example` and
  edit it) and `initramfs/etc/udhcpc.script`
- WiFi kernel modules under
  `/lib/modules/<KREL>/kernel/drivers/net/wireless/marvell/mwifiex/`
  (`mwifiex.ko` and `mwifiex_sdio.ko`, copied from step 1's `modout/`).
  **Update the `K=` line in `initramfs/init`** to your exact `KREL` (the
  original had `K=5.17.0-rc4-next-20220217`).
- `/lib/firmware/mrvl/*.bin` (provided) and `/bootfiles/` (provided)

Quick layout example:

```sh
cd /path/to/resurface2
cp -a initramfs initramfs-full

# busybox static armhf
wget -O /tmp/busybox-static.deb https://deb.debian.org/debian/pool/main/b/busybox/busybox-static_1.35.0-4+b3_armhf.deb
dpkg-deb -x /tmp/busybox-static.deb /tmp/bb
cp /tmp/bb/bin/busybox initramfs-full/bin/busybox
chmod +x initramfs-full/bin/busybox
(cd initramfs-full/bin && for a in sh ash mount umount mkdir ls cat cp mv rm ln chmod sleep ifconfig udhcpc ping wget wc gzip dd sync hexdump blkid insmod poweroff echo; do ln -sf busybox "$a"; done)

# wpa_supplicant + libs: either copy from an armhf Debian/RPi rootfs
# (e.g. extract wpasupplicant + libc6 + libnl-3-200 + libnl-genl-3-200 +
# libdbus-1-3 + libpcsclite1 + libreadline8 + libncursesw6 into initramfs-full),
# or from the Arch Linux ARM rootfs (/usr/bin/wpa_supplicant + ldd libs).
# Ensure the loader is at initramfs-full/lib/ld-linux-armhf.so.3.

KREL=$(ls modout/lib/modules | head -1)
sed -i "s/^K=.*/K=$KREL/" initramfs-full/init
mkdir -p initramfs-full/lib/modules
cp -a modout/lib/modules/"$KREL" initramfs-full/lib/modules/

cp initramfs-full/etc/wpa_supplicant/wpa_supplicant-mlan0.conf.example \
   initramfs-full/etc/wpa_supplicant/wpa_supplicant-mlan0.conf
# edit SSID/PSK above
```

## 4. Build the installer kernel image

The installer is the same `grate-linux` kernel with `initramfs-full/` embedded
via `CONFIG_INITRAMFS_SOURCE`:

```sh
cd /path/to/resurface2/grate-linux
cp ../kernel/config.v14.keep .config
# merge installer fragment, then point INITRAMFS_SOURCE at the assembled tree
cat ../kernel/extra.fragment >> .config
sed -i "s#CONFIG_INITRAMFS_SOURCE=.*#CONFIG_INITRAMFS_SOURCE=\"$PWD/../initramfs-full\"#" .config
make olddefconfig
make -j"$(nproc)" zImage
cp arch/arm/boot/zImage ../boot-installer.efi
```

The resulting `boot-installer.efi` is ~20 MB (because the initramfs is
embedded). The original deployed name was `boot-installer-v10.efi`.

## 5. Flash / install to eMMC and set up dual boot

1. Create a FAT32 USB stick and put the installer kernel on it using the
   Surface 2 boot layout: `boot.efi` = `boot-installer.efi`,
   `EfiFileChainloader.efi`, `tegra114-microsoft-surface-2.dtb`,
   `cmdline.txt` (`dtb=tegra114-microsoft-surface-2.dtb root=/dev/mmcblk0p5 rootfstype=ext4 console=tty1 cpuidle.off=1 rootwait rw`),
   and `startup.nsh`. (The `rt2-linux` boot image builder shows the same FAT32
   layout.) Boot holding **Volume Down**; wait for the known ~7 minute UEFI
   delay if not using the chainloader.
2. The installer runs `initramfs/init`: finds the internal ESP among p1-p3,
   backs up the Windows BCD, brings up `mlan0` using
   `wpa_supplicant-mlan0.conf`, DHCPs, pings the configured server IP (`192.168.1.10` in this repo), downloads
   `rootfs.img.gz`, writes it to `/dev/mmcblk0p5`, copies boot files to the
   ESP, installs the BCD entry, and powers off.
3. Boot Windows RT as Administrator, open `cmd` and run:
   ```cmd
   mountvol S: /s
   S:\setup-dualboot2.cmd
   ```
   (or `S:\setup-dualboot.cmd`; see `scripts/setup-dualboot2.cmd`). This adds
   the "Linux (Arch)" entry to the Windows boot menu.
4. Boot Linux (hold Volume Down for USB recovery if needed). First login is
   `root` with the password you set; check `ip a` for `mlan0`/`wlan0`,
   `dmesg | grep -Ei 'mwifiex|sdhci|mxt|wm8962|tegra'`, and
   `cat /sys/class/power_supply/*/uevent`.

Runtime helpers:
- `scripts/battery-metrics.sh`: reads `/sys/class/power_supply/sbs-2-000b` and
  writes `/var/lib/node-exporter/textfile/battery.prom` (schedule it from a
  systemd timer or cron).
- `scripts/pulse-kiosk.py`: minimal GTK3/WebKit2GTK kiosk loading
  `PULSE_URL` (default `http://192.168.1.10:8130/`, reload every 900 s).
  Requires `gtk3` and `webkit2gtk-4.1` on the rootfs.

## 6. Alternative: upstream `rt2-linux` USB + SD-card flow

The `rt2-linux/` snapshot contains the upstream Docker build system that boots
the kernel from a FAT32 USB stick and uses a Raspberry Pi OS Bookworm rootfs on
micro-SD. Quick start:

```sh
cd rt2-linux
docker build -t surface2-build .
docker run --rm --privileged -v "$PWD/output:/work/output" surface2-build prebuilt
```

It creates `output/surface2-boot-usb.img` and `output/surface2-rootfs-sdcard.img`
using the prebuilt kernel zip from `files.open-rt.party` and Raspberry Pi OS
Lite. `full` rebuilds the kernel from source, `dtb` compiles the custom DTS, and
`kernel` rebuilds kernel + modules. See `rt2-linux/README.md` and
`rt2-linux/docs/dts-testing-guide.md` for DTS testing and recovery notes.

Known quirks (from upstream docs):
- The Surface 2 UEFI `LoadImage` bug adds ~7 min delay for non-EDK2 kernels;
  `EfiFileChainloader` bypasses it.
- Keep `CONFIG_WINDOWS_RT=y` + `CONFIG_WINDOWS_RT_SECUREBOOT_SKIP=y` so the EFI
  stub honors the `dtb=` argument.
- A black screen happens randomly on some boots; power cycle to retry.
- `DRM_TEGRA` breaks the firmware-initialized DSI panel; `configs/surface2_defconfig_fragment`
  keeps `DRM_TEGRA` disabled and uses simplefb.

## Firmware / WiFi

Marvell `mwifiex_sdio` (`mlan0`) firmware files are in `firmware/mrvl/` and
`initramfs/lib/firmware/mrvl/`: `sd8797_uapsta.bin`, `txpower_US.bin`,
`txpower_JP.bin`. They are also mirrored at
https://files.open-rt.party/Linux/Other/sd8797_firmware.zip. Real WiFi PSK and
the default root password are intentionally left out of this public repo; edit
the example configs locally.

## License

Repository scripts, configs and documentation are MIT licensed (see `LICENSE`).
Third-party components keep their own licenses: the `rt2-linux/` snapshot is
MIT (upstream), `grate-linux` is GPL-2.0 (kernel source is not vendored here;
included boot files are device boot aids), and Marvell firmware blobs are
provided for hardware compatibility under their vendor terms.
