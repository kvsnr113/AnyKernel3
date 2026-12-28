select_option() {
  ui_print " [SELECT] $1 "
  ui_print " [+]: $2"
  ui_print " [-]: $3"

  SELECT_RESULT=""
  while true; do
    key_event=$(getevent -qlc 1)
    case "$key_event" in
      *"KEY_VOLUMEUP"*"DOWN"*|*"KEY_VOLUMEUP"*"1"*)
        ui_print " --> Selected : $2" " "
        SELECT_RESULT="$2"
        break
        ;;
      *"KEY_VOLUMEDOWN"*"DOWN"*|*"KEY_VOLUMEDOWN"*"1"*)
        ui_print " --> Selected : $3" " "
        SELECT_RESULT="$3"
        break
        ;;
    esac
    sleep 0.1
  done
  echo "$SELECT_RESULT"
}

configure_manual() {
  select_option "ROM type" "AOSP/CLO" "MIUI/HyperOS"
  rom_sel="$SELECT_RESULT"
  case "$rom_sel" in
    *AOSP*|*CLO*)
      rom="rom_aosp"
      if [[ "$devicename" == "pipa" ]]; then
        dtbo="dtbo_def_pipa"
      else
        dtbo="dtbo_def"
      fi
      ;;
    *MIUI*|*HyperOS*)
      rom="rom_oem"
      if [[ "$devicename" == "pipa" ]]; then
        dtbo="dtbo_oem_pipa"
      else
        dtbo="dtbo_oem"
      fi
      ;;
  esac

  select_option "Efficient CPU frequency table" "Yes" "Default"
  dtb_sel="$SELECT_RESULT"
  case "$dtb_sel" in
    *Yes*) dtb="dtb_effcpu" ;;
    *) dtb="dtb_def" ;;
  esac

  if [[ "$devicename" == "alioth" ]]; then
    select_option "Battery Profile" "5000mAh" "Default"
    batt_sel="$SELECT_RESULT"
    case "$batt_sel" in
      *5000*) batt="batt_5k" ;;
      *) batt="batt_def" ;;
    esac
  else
    batt="batt_def"
  fi

  ui_print " Manual setup done !" " "
  sleep 0.5
}

configure_auto() {
  sleep 0.5
  miprops="$(file_getprop /vendor/build.prop "ro.vendor.miui.build.region" 2>/dev/null)"
  if [[ -z "$miprops" ]]; then
    miprops="$(file_getprop /product/etc/build.prop "ro.miui.build.region" 2>/dev/null)"
  fi
  case "$miprops" in
    cn|in|ru|id|eu|tr|tw|gb|global|mx|jp|kr|lm|cl|mi)
      ui_print " [AUTO]: Miui/HyperOS ROM detected"
      rom="rom_oem"
      if [[ "$devicename" == "pipa" ]]; then
        dtbo="dtbo_oem_pipa"
      else
        dtbo="dtbo_oem"
      fi
      ;;
    *)
      ui_print " [AUTO]: AOSP/CLO ROM detected"
      rom="rom_aosp"
      if [[ "$devicename" == "pipa" ]]; then
        dtbo="dtbo_def_pipa"
      else
        dtbo="dtbo_def"
      fi
     ;;
  esac

  sleep 0.5
  if [[ "$ZIPFILE" == *effcpu* || "$ZIPFILE" == *EFFCPU* ]]; then
    ui_print " [AUTO]: Using efficient CPU frequency table"
    dtb="dtb_effcpu"
  else
    ui_print " [AUTO]: Using default CPU frequency table"
    dtb="dtb_def"
  fi

  sleep 0.5
  if [[ "$devicename" == "alioth" ]]; then
    if [[ "$ZIPFILE" == *5k* || "$ZIPFILE" == *5K* ]]; then
      ui_print " [AUTO]: Using 5K battery profile"
      batt="batt_5k"
    else
      ui_print " [AUTO]: Using stock alioth battery profile"
      batt="batt_def"
    fi
  else
    batt="batt_def"
  fi

  ui_print " " " Auto setup done !" " "
  sleep 0.5
}

choose_config_mode() {
  ui_print " " " [SELECT] Kernel installation setup :"
  ui_print " [Volume +]: Manual setup "
  ui_print " [Volume -]: Auto setup "

  local timeout=10
  local start now key_event

  start=$(date +%s)

  while :; do
    key_event=$(timeout 0.2 getevent -qlc 1 2>/dev/null)

    if [ -n "$key_event" ]; then
      if echo "$key_event" | grep -q "KEY_VOLUMEUP"; then
        ui_print " --> Selected : Manual setup" " "
        configure_manual
        return 0
      fi

      if echo "$key_event" | grep -q "KEY_VOLUMEDOWN"; then
        ui_print " --> Selected : Auto setup" " "
        configure_auto
        return 0
      fi
    fi

    now=$(date +%s)
    if [ $((now - start)) -ge $timeout ]; then
      ui_print " ! Timeout reached ! " " "
      configure_auto
      return 0
    fi
  done
}

if [[ -f /vendor/OemPorts10T.prop ]] ||
  [[ -f /vendor/etc/init/OemPorts10T.rc ]]; then
  ui_print " ! OPLUS port ROM by Dandaa is no longer supported !"
  abort " " Unsupported ROM. Aborting..." "
fi

sleep 0.5
if [[ "$SIDELOAD" == "1" ]]; then
  ui_print " " " ! Sideloading detected, overriding to manual setup !"
  configure_manual
else
  choose_config_mode
fi


mv *-Image $AKHOME/Image
mv *-dtb $AKHOME/dtb
mv *-dtbo.img $AKHOME/dtbo.img

dump_boot

ui_print " Applying setup result..." " "
ui_print " Patched cmdline: "
ui_print " e404_args=$rom,$dtbo,$dtb,$batt"
patch_cmdline "e404_args" "e404_args=$rom,$dtbo,$dtb,$batt"

write_boot

ui_print " " " Custom Kernel by Project 113 "
ui_print " " " --- Install Complete --- "