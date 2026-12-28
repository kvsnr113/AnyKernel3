### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers
# Modified by Project 113

DEVICE_TARGET=munch

properties() { '
kernel.string=
do.devicecheck=1
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=1
device.name1=
device.name2=
device.name3=
device.name4=
device.name5=
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
'; }

BLOCK=auto;
IS_SLOT_DEVICE=auto;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;
NO_BLOCK_DISPLAY=1;

# AK3 core functions/variables
. tools/ak3-core.sh;

# Device-specific install scripts
case "$DEVICE_TARGET" in
    marble)
        . tools/marble_install.sh ;;
    munch|alioth|apollo|lmi|pipa)
        . tools/sm8250_install.sh ;;
    # And other future device i might maintain
    *)
        abort "Unknown: $DEVICE_TARGET";;
esac


