# Curated vendor-safe patches from platform/sm8250 and target/z3q that timelm needs
# (Linux 4.19 kernel, ARM32 vendor HAL runtime, Keymaster 4.0, ION/GPU SEPolicy, One UI 9 framework fixes).
# Applied before target/timelm patches 01..06 so smali context matches the z3q One UI 9 base.
SHARED_SM8250_PATCHES=(
    # Critical: ARM32 vendor HAL runtime, 4.19 kernel, ION/GPU, bootloop guards
    "platform/sm8250/patches/island32"
    "platform/sm8250/patches/gpu_meminfo_guard"
    "platform/sm8250/patches/displayquality_fix"
    "platform/sm8250/patches/gpu_ion_compat"
    "platform/sm8250/patches/fsverity"
    "platform/sm8250/patches/apexd_loop"
    "platform/sm8250/patches/fw_native_zygote_guard"
    "platform/sm8250/patches/fw_dropbox_wtf"
    "platform/sm8250/patches/fw_ipo"
    # One UI 9 / Keymaster 4.0 / UI / RIL / DeX / Settings / Storage / Audio / Identity
    "platform/sm8250/patches/aod_live_clock"
    "platform/sm8250/patches/applock"
    "platform/sm8250/patches/call_screening"
    "platform/sm8250/patches/context_engine"
    "platform/sm8250/patches/edge_lighting"
    "platform/sm8250/patches/emulated_storage"
    "platform/sm8250/patches/miscs"
    "platform/sm8250/patches/settings_dialog"
    "platform/sm8250/patches/lockscreen_em_token"
    "platform/sm8250/patches/engineering_mode"
    "platform/sm8250/patches/cid_activation"
    "platform/sm8250/patches/dex_transient_desk"
    "platform/sm8250/patches/autohotspot_unbind"
    "platform/sm8250/patches/work_profile"
    "platform/sm8250/patches/locksettings_owner"
    "platform/sm8250/patches/media_permissions"
    "platform/sm8250/patches/netmode_defnet"
    "platform/sm8250/patches/drm_requires_secure_decoder"
    "platform/sm8250/patches/hotspot_bridge"
    "platform/sm8250/patches/fw_honeyboard_country"
    "platform/sm8250/patches/fw_location_china_gms"
    "platform/sm8250/patches/sendhelp_cn_map"
    "platform/sm8250/patches/uicc_apps_enabled"
    "platform/sm8250/patches/uicc_oem_guard"
    # SM8250 OMX / DRM / Smart View compatibility (does not affect Codec2 recording)
    "platform/sm8250/patches/stagefright_cmdline_fix"
    "platform/sm8250/patches/media_secure_input"
    "platform/sm8250/patches/media_surface_compat"
    "platform/sm8250/patches/wfd_smartview_fix"
    # Remove S-Pen stack inherited from S24 Ultra source
    "target/z3q/patches/spen_remove"
)

for _shared_mod in "${SHARED_SM8250_PATCHES[@]}"; do
    if [ -d "$SRC_DIR/$_shared_mod" ]; then
        APPLY_MODULE "$SRC_DIR/$_shared_mod" || return 1
    else
        LOGW "Shared patch directory not found, skipping: $_shared_mod"
    fi
done

unset SHARED_SM8250_PATCHES _shared_mod
