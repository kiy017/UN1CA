# Install LG V60 (timelm) system/product/system_ext prebuilts from prebuilts/lg/timelm
PREBUILT_DIR="$SRC_DIR/$TARGET_PREBUILT_FIRMWARE"

if [ ! -d "$PREBUILT_DIR" ]; then
    ABORT "Prebuilt directory not found: $PREBUILT_DIR"
fi

# System configs, permissions, init scripts, CSC, framework, libs & priv-apps
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/etc/audio_effects_sec.xml" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/etc/audio_policy_configuration_sec.xml" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/etc/camera_config.xml" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/etc/solution_config.xml" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/etc/default-permissions/default-permissions-timelm.xml" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/etc/init/init.timelm.usb.rc" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/etc/init/init.timelm.sim.rc" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/etc/init/update_engine.rc" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/bin/update_engine" 0 2000 755 "u:object_r:update_engine_exec:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/bin/update_engine_client" 0 2000 755 "u:object_r:system_file:s0"
SET_METADATA "system" "system/lib64/update_engine" 0 0 755 "u:object_r:system_lib_file:s0"
while IFS= read -r lib; do
    ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/lib64/update_engine/$(basename "$lib")" 0 0 644 "u:object_r:system_lib_file:s0"
done < <(find "$PREBUILT_DIR/system/lib64/update_engine" -maxdepth 1 -type f -name "*.so" | sort)
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/etc/permissions/com.lge.camerasolution.xml" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/etc/permissions/privapp-permissions-lge-audio.xml" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/etc/sysconfig/lge_camera_hiddenapi_whitelist.xml" 0 0 644 "u:object_r:system_file:s0"
SET_METADATA "system" "system/csc" 0 0 755 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/csc/imsupdate.json" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/framework/com.lge.camerasolution.jar" 0 0 644 "u:object_r:system_file:s0"

while IFS= read -r lib; do
    ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/lib64/$(basename "$lib")" 0 0 644 "u:object_r:system_lib_file:s0"
done < <(find "$PREBUILT_DIR/system/lib64" -maxdepth 1 -type f -name "*.so" | sort)

for app in QuadDACPanel LGEAISound LgeResourcesPort LGCameraSolution; do
    SET_METADATA "system" "system/priv-app/$app" 0 0 755 "u:object_r:system_file:s0"
    ADD_TO_WORK_DIR "$PREBUILT_DIR" "system" "system/priv-app/$app/$app.apk" 0 0 644 "u:object_r:system_file:s0"
done

# Product LG Camera app, configs, permissions & timelm RRO
ADD_TO_WORK_DIR "$PREBUILT_DIR" "product" "etc/camera_config.xml" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "product" "etc/solution_config.xml" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "product" "etc/permissions/privapp-permissions-lg-camera.xml" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "product" "overlay/framework-res__auto_generated_rro_product.apk" 0 0 644 "u:object_r:system_file:s0"
SET_METADATA "product" "priv-app/LGCameraApp" 0 0 755 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "product" "priv-app/LGCameraApp/LGCameraApp.apk" 0 0 644 "u:object_r:system_file:s0"

# system_ext camera configs & LGE VINTF compatibility matrix
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system_ext" "etc/camera_config.xml" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system_ext" "etc/solution_config.xml" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$PREBUILT_DIR" "system_ext" "etc/vintf/compatibility_matrix.xml" 0 0 644 "u:object_r:system_file:s0"

unset PREBUILT_DIR
