# Product FRP block device path (Samsung default /dev/block/persistent fails PersistentDataBlockService)
SET_PROP "product" "ro.frp.pst" "/dev/block/bootdevice/by-name/frp"
SET_PROP "product" "ro.product.ab_ota_partitions" "boot,dtbo,odm,product,recovery,system,system_ext,vbmeta,vbmeta_system,vendor"

# system_ext properties
SET_PROP "system_ext" "ro.sf.lcd_density" "420"
SET_PROP "system_ext" "ro.fastbootd.available" "true"

# System properties
SET_PROP "system" "ro.boot.em.model" "SM-G988N"
SET_PROP "system" "ro.csc.sales_code" "EUX"
SET_PROP "system" "ro.csc.omcnw_code" "EUX"
SET_PROP "system" "ro.csc.country_code" "Europe"
SET_PROP "system" "ro.csc.countryiso_code" "GB"
SET_PROP "system" "persist.omc.sales_code" "EUX"
SET_PROP "system" "persist.sys.omc_support" "true"
SET_PROP "system" "ril.official_cscver" "G988NOXM3HWH9"

# Always enable ADB on clean flash / boot (init.qcom.usb.rc propagates persist.vendor.usb.config -> persist.sys.usb.config & sys.usb.config)
SET_PROP "system" "persist.sys.usb.config" "adb"
SET_PROP "product" "persist.sys.usb.config" "adb"
SET_PROP "vendor" "persist.sys.usb.config" "adb"
SET_PROP "vendor" "persist.vendor.usb.config" "adb"
SET_PROP "odm" "persist.sys.usb.config" "adb"
SET_PROP "system" "ro.adb.secure" "0"
SET_PROP "vendor" "ro.adb.secure" "0"

# Remove unconditional ro.telephony.sim_slots.count (from platform/sm8250/patches/miscs)
# so init can gate single-SIM vs dual-SIM dynamically on ro.boot.vendor.lge.sim_num
SET_PROP "system" "ro.telephony.sim_slots.count" --delete

# Samsung Galaxy S20 Ultra 5G (z3q / SM-G988N) device identity across vendor/odm/vendor_dlkm
# so Google Play Store & Galaxy Store recognize the device as Samsung and allow Samsung apps
SET_PROP "vendor" "ro.product.vendor.brand" "samsung"
SET_PROP "vendor" "ro.product.vendor.device" "z3q"
SET_PROP "vendor" "ro.product.vendor.manufacturer" "samsung"
SET_PROP "vendor" "ro.product.vendor.model" "SM-G988N"
SET_PROP "vendor" "ro.product.vendor.name" "z3qksx"
SET_PROP "vendor" "ro.vendor.build.fingerprint" "samsung/z3qksx/z3q:13/TP1A.220624.014/G988NKSU3HWH9:user/release-keys"
SET_PROP "odm" "ro.product.odm.brand" "samsung"
SET_PROP "odm" "ro.product.odm.device" "z3q"
SET_PROP "odm" "ro.product.odm.manufacturer" "samsung"
SET_PROP "odm" "ro.product.odm.model" "SM-G988N"
SET_PROP "odm" "ro.product.odm.name" "z3qksx"
SET_PROP "odm" "ro.odm.build.fingerprint" "samsung/z3qksx/z3q:13/TP1A.220624.014/G988NKSU3HWH9:user/release-keys"
VENDOR_DLKM_PROP="$WORK_DIR/vendor/vendor_dlkm/etc/build.prop"
if [ -f "$VENDOR_DLKM_PROP" ]; then
    sed -i \
        -e 's|^ro\.product\.vendor_dlkm\.brand=.*|ro.product.vendor_dlkm.brand=samsung|' \
        -e 's|^ro\.product\.vendor_dlkm\.device=.*|ro.product.vendor_dlkm.device=z3q|' \
        -e 's|^ro\.product\.vendor_dlkm\.manufacturer=.*|ro.product.vendor_dlkm.manufacturer=samsung|' \
        -e 's|^ro\.product\.vendor_dlkm\.model=.*|ro.product.vendor_dlkm.model=SM-G988N|' \
        -e 's|^ro\.product\.vendor_dlkm\.name=.*|ro.product.vendor_dlkm.name=z3qksx|' \
        -e 's|^ro\.vendor_dlkm\.build\.fingerprint=.*|ro.vendor_dlkm.build.fingerprint=samsung/z3qksx/z3q:13/TP1A.220624.014/G988NKSU3HWH9:user/release-keys|' \
        "$VENDOR_DLKM_PROP"
fi
unset VENDOR_DLKM_PROP
SET_PROP "system" "dalvik.vm.heapstartsize" "16m"
SET_PROP "system" "dalvik.vm.heapgrowthlimit" "384m"
SET_PROP "system" "dalvik.vm.heapsize" "512m"
SET_PROP "system" "dalvik.vm.heaptargetutilization" "0.75"
SET_PROP "system" "dalvik.vm.heapminfree" "2m"
SET_PROP "system" "dalvik.vm.heapmaxfree" "8m"
SET_PROP "system" "vendor.camera.aux.packagelist" "org.codeaurora.snapcam,org.lineageos.aperture,org.lineageos.aperture.dev,com.lge.camera"
SET_PROP "system" "persist.vendor.camera.privapp.list" "com.lge.camera"
SET_PROP "system" "ro.product.lge.audio.4mic" "true"
SET_PROP "system" "ro.product.lge.hifi_rec_asmr" "true"
SET_PROP "system" "ro.sf.init.lcd_density" "420"
SET_PROP "system" "ro.sf.lcd_density" "420"
SET_PROP "system" "audio.offload.disable" "true"
SET_PROP "system" "ro.audio.spatializer_enabled" "true"
SET_PROP "system" "debug.codec2.stop_hal_before_surface" "1"
SET_PROP "system" "debug.stagefright.ccodec" "4"
SET_PROP "system" "vendor.display.enable_brightness_drm_prop" "1"
SET_PROP "system" "ro.product.brand" "samsung"
SET_PROP "system" "ro.product.manufacturer" "samsung"
SET_PROP "system" "ro.surface_flinger.use_content_detection_for_refresh_rate" "false"
SET_PROP "system" "ro.surface_flinger.set_idle_timer_ms" "0"
SET_PROP "system" "ro.surface_flinger.set_touch_timer_ms" "0"
SET_PROP "system" "vendor.display.enable_optimize_refresh" "0"
SET_PROP "system" "vendor.display.disable_content_fps_hint" "1"
SET_PROP "system" "vendor.display.disable_compositor_tid_hint" "1"
SET_PROP "system" "persist.config.chimera.enable" "false,false"
SET_PROP "system" "sys.config.activelaunch_enable" "false"
SET_PROP "system" "debug.sf.enable_hwc_vds" "0"
SET_PROP "system" "debug.sf.latch_unsignaled" "1"
SET_PROP "system" "ro.sys.fw.bg_apps_limit" "128"
SET_PROP "system" "debug.sf.use_phase_offsets_as_durations" "1"
SET_PROP "system" "debug.sf.late.sf.duration" "10500000"
SET_PROP "system" "debug.sf.late.app.duration" "16600000"
SET_PROP "system" "debug.sf.early.sf.duration" "16600000"
SET_PROP "system" "debug.sf.early.app.duration" "16600000"
SET_PROP "system" "debug.sf.earlyGl.sf.duration" "16600000"
SET_PROP "system" "debug.sf.earlyGl.app.duration" "16600000"
SET_PROP "system" "ro.slmk.dha_cached_min" "4"
SET_PROP "system" "ro.slmk.dha_cached_max" "22"
SET_PROP "system" "ro.slmk.dha_empty_min" "8"
SET_PROP "system" "ro.slmk.dha_empty_max" "48"
SET_PROP "system" "ro.slmk.dha_2ndprop_thMB" "8192"
SET_PROP "system" "ro.slmk.freelimit_val" "13"
SET_PROP "system" "ro.slmk.2nd.dha_cached_min" "4"
SET_PROP "system" "ro.slmk.2nd.dha_cached_max" "22"
SET_PROP "system" "ro.slmk.2nd.dha_empty_min" "8"
SET_PROP "system" "ro.slmk.2nd.dha_empty_max" "48"
SET_PROP "system" "ro.slmk.add_bonusEFK" "2"
SET_PROP "system" "ro.slmk.v_bonusEFK" "175944"
SET_PROP "system" "ro.slmk.dha_pwhl_key" "540"
SET_PROP "system" "ro.slmk.custom_sw_limit" "325"
SET_PROP "system" "ro.slmk.2nd.custom_sw_limit" "325"
SET_PROP "system" "ro.slmk.psi_medium" "70"
SET_PROP "system" "ro.slmk.psi_critical" "100"
SET_PROP "system" "ro.slmk.dha_pwhl_chn_key" "6660"
SET_PROP "system" "ro.slmk.2nd.dha_pwhl_chn_key" "6660"
SET_PROP "system" "ro.slmk.base_swaptotal" "2560"
SET_PROP "system" "ro.slmk.cam_dha_ver" "3"
SET_PROP "system" "ro.slmk.dha_th_rate" "3.0"
SET_PROP "system" "ro.slmk.use_bg_keeping_policy" "true"

# Audio Eraser on playback (VoiceBooster) on primary output (timelm plays music on primary, not deep_buffer)
STAGE_POLICY="$WORK_DIR/system/system/etc/stage_policy.conf"
if [ -f "$STAGE_POLICY" ] && grep -q "STAGE_EFFECT_VOICE_BOOSTER" "$STAGE_POLICY" && \
        ! grep -q "STAGE_EFFECT_VOICE_BOOSTER:lazy|STAGE_EFFECT_DOLBY" "$STAGE_POLICY"; then
    LOG "- Adding VoiceBooster to primary output stages in stage_policy.conf"
    EVAL "awk '
        /^primary \\{/ { p = 1 }
        p && /^\\}/ { p = 0 }
        p && /^                    prefx STAGE_EFFECT_DOLBY\$/ { sub(/STAGE_EFFECT_DOLBY\$/, \"STAGE_EFFECT_VOICE_BOOSTER:lazy|STAGE_EFFECT_DOLBY\") }
        { print }
    ' \"$STAGE_POLICY\" > \"$STAGE_POLICY.tmp\" && mv -f \"$STAGE_POLICY.tmp\" \"$STAGE_POLICY\"" || return 1
fi

# Enable call screening mode in Samsung audio_policy_configuration_sec.xml
SEC_AUDIO_POLICY="$WORK_DIR/system/system/etc/audio_policy_configuration_sec.xml"
if [ -f "$SEC_AUDIO_POLICY" ] && ! grep -q "call_screen_mode_supported=" "$SEC_AUDIO_POLICY" && \
        [ "$(grep -c "<globalConfiguration " "$SEC_AUDIO_POLICY")" = 1 ]; then
    LOG "- Enabling call_screen_mode_supported in audio_policy_configuration_sec.xml"
    sed -i 's|<globalConfiguration |<globalConfiguration call_screen_mode_supported="true" |' "$SEC_AUDIO_POLICY"
fi

# Create /data/system/.aasa/databases on post-fs-data (fixes SecurityPolicy Setup Wizard crash)
# and gate dual-SIM vs single-SIM props on ro.boot.vendor.lge.sim_num
INIT_SYSFW="$WORK_DIR/system/system/etc/init/init.sysfw.rc"
if [ -f "$INIT_SYSFW" ] && ! grep -q "/data/system/.aasa/databases" "$INIT_SYSFW"; then
    LOG "- Adding /data/system/.aasa/databases mkdir and SIM-count gating to init.sysfw.rc"
    {
        echo ""
        echo "on early-init && property:ro.boot.vendor.lge.sim_num=2"
        echo "    setprop ro.multisim.simslotcount 2"
        echo "    setprop ro.vendor.multisim.simslotcount 2"
        echo "    setprop ro.telephony.sim_slots.count 2"
        echo "    setprop persist.radio.multisim.config dsds"
        echo "    setprop persist.vendor.lge.data.ltedsds 1"
        echo ""
        echo "on early-init && property:ro.boot.vendor.lge.sim_num=1"
        echo "    setprop ro.multisim.simslotcount 1"
        echo "    setprop ro.vendor.multisim.simslotcount 1"
        echo "    setprop ro.telephony.sim_slots.count 1"
        echo "    setprop persist.radio.multisim.config ss"
        echo ""
        echo "on post-fs-data"
        echo "    mkdir /data/system/.aasa 0770 system system"
        echo "    mkdir /data/system/.aasa/databases 0770 system system"
        echo ""
        echo "on property:sys.boot_completed=1"
        echo "    write /sys/devices/platform/lge-unified-nodes/status_boot 1"
        echo ""
        echo "on property:sys.timelm.torch_level=1"
        echo "    write /sys/class/leds/led:torch_0/brightness 13"
        echo "    write /sys/class/leds/led:torch_1/brightness 13"
        echo "    write /sys/class/leds/led:switch_2/brightness 1"
        echo "    setprop sys.timelm.torch_level 0"
        echo ""
        echo "on property:sys.timelm.torch_level=2"
        echo "    write /sys/class/leds/led:torch_0/brightness 25"
        echo "    write /sys/class/leds/led:torch_1/brightness 25"
        echo "    write /sys/class/leds/led:switch_2/brightness 1"
        echo "    setprop sys.timelm.torch_level 0"
        echo ""
        echo "on property:sys.timelm.torch_level=3"
        echo "    write /sys/class/leds/led:torch_0/brightness 50"
        echo "    write /sys/class/leds/led:torch_1/brightness 50"
        echo "    write /sys/class/leds/led:switch_2/brightness 1"
        echo "    setprop sys.timelm.torch_level 0"
        echo ""
        echo "on property:sys.timelm.torch_level=4"
        echo "    write /sys/class/leds/led:torch_0/brightness 75"
        echo "    write /sys/class/leds/led:torch_1/brightness 75"
        echo "    write /sys/class/leds/led:switch_2/brightness 1"
        echo "    setprop sys.timelm.torch_level 0"
        echo ""
        echo "on property:sys.timelm.torch_level=5"
        echo "    write /sys/class/leds/led:torch_0/brightness 100"
        echo "    write /sys/class/leds/led:torch_1/brightness 100"
        echo "    write /sys/class/leds/led:switch_2/brightness 1"
        echo "    setprop sys.timelm.torch_level 0"
    } >> "$INIT_SYSFW"
fi
unset INIT_SYSFW STAGE_POLICY SEC_AUDIO_POLICY
