# 1. Append LGE 202604 public type stubs to system/etc/selinux/mapping/202604.cil
CIL_202604="$WORK_DIR/system/system/etc/selinux/mapping/202604.cil"
if [ -f "$CIL_202604" ]; then
    LOG "- Appending LGE public type stubs to mapping/202604.cil"
    while IFS= read -r line; do
        [ -z "$line" ] && continue
        grep -q -F "$line" "$CIL_202604" || echo "$line" >> "$CIL_202604"
    done < "$MODPATH/timelm_202604.cil"
fi

# 2. Append 23 deduplicated Samsung OEM UIDs to plat_seapp_contexts
SEAPP="$WORK_DIR/system/system/etc/selinux/plat_seapp_contexts"
if [ -f "$SEAPP" ]; then
    LOG "- Appending Samsung OEM UIDs to plat_seapp_contexts"
    while IFS= read -r line; do
        [ -z "$line" ] && continue
        grep -q -F "$line" "$SEAPP" || echo "$line" >> "$SEAPP"
    done < "$MODPATH/timelm_seapp_contexts"
fi

# 3. Append validated Enforcing allow rules to plat_sepolicy.cil
PLAT_CIL="$WORK_DIR/system/system/etc/selinux/plat_sepolicy.cil"
if [ -f "$PLAT_CIL" ]; then
    LOG "- Appending timelm Enforcing rules to plat_sepolicy.cil"
    while IFS= read -r line; do
        [ -z "$line" ] && continue
        grep -q -F "$line" "$PLAT_CIL" || echo "$line" >> "$PLAT_CIL"
    done < "$MODPATH/timelm_enforcing_rules.cil"
fi

# 4. Label persist.sys.sec_subid as radio_prop in system_ext_property_contexts
if $TARGET_OS_BUILD_SYSTEM_EXT_PARTITION; then
    SEXT_PROP="$WORK_DIR/system_ext/etc/selinux/system_ext_property_contexts"
else
    SEXT_PROP="$WORK_DIR/system/system/system_ext/etc/selinux/system_ext_property_contexts"
fi
if [ -f "$SEXT_PROP" ] && ! grep -q "^persist\.sys\.sec_subid" "$SEXT_PROP"; then
    LOG "- Labeling persist.sys.sec_subid in system_ext_property_contexts"
    echo "persist.sys.sec_subid u:object_r:radio_prop:s0 exact string" >> "$SEXT_PROP"
fi
if [ -f "$SEXT_PROP" ] && ! grep -q "^sys\.timelm\.torch_level" "$SEXT_PROP"; then
    LOG "- Labeling sys.timelm.torch_level in system_ext_property_contexts"
    echo "sys.timelm.torch_level u:object_r:aod_prop:s0 exact string" >> "$SEXT_PROP"
fi

unset CIL_202604 SEAPP PLAT_CIL SEXT_PROP
