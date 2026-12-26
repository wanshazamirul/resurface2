#!/bin/bash
set -e
git config --global --add safe.directory /work/linux
cd /work/linux
git checkout -f 21d89a4d5
cp /work/config.v14.keep .config
make olddefconfig >/dev/null
echo KREL=$(cat include/config/kernel.release)
echo INITRAMFS=$(grep ^CONFIG_INITRAMFS_SOURCE .config)
grep -E '^CONFIG_(SMP|NR_CPUS|TUN|OVERLAY_FS|CFS_BANDWIDTH|IP_NF_RAW)=' .config
make clean >/dev/null 2>&1 || true
make -j4 zImage modules > /work/kernel-build-v15.log 2>&1
cp arch/arm/boot/zImage /work/boot-runtime-v15.efi
rm -rf /work/modout-v15 && mkdir -p /work/modout-v15
make modules_install INSTALL_MOD_PATH=/work/modout-v15 > /work/modout-v15.log 2>&1
KREL=$(cat include/config/kernel.release)
echo BUILT_KREL=$KREL
ls -la /work/boot-runtime-v15.efi
find /work/modout-v15/lib/modules -maxdepth 1 -mindepth 1
