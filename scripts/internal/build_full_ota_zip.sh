#!/usr/bin/env bash
# Copyright (c) 2023 Salvo Giangreco
# SPDX-License-Identifier: GPL-3.0-or-later

# [
source "$SRC_DIR/scripts/utils/install_utils.sh" || exit 1

TMP_DIR="$OUT_DIR/target/$TARGET_CODENAME/zip"

PRIVATE_KEY_PATH="$SRC_DIR/security/"
PUBLIC_KEY_PATH="$SRC_DIR/security/"
if ${ROM_OTA_ENABLED:-false} || $ROM_IS_OFFICIAL; then
    PRIVATE_KEY_PATH+="unica_ota"
    PUBLIC_KEY_PATH+="unica_ota"
else
    PRIVATE_KEY_PATH+="aosp_testkey"
    PUBLIC_KEY_PATH+="aosp_testkey"
fi
PRIVATE_KEY_PATH+=".pk8"
PUBLIC_KEY_PATH+=".x509.pem"

if [ ! -s "$PRIVATE_KEY_PATH" ] || [ ! -s "$PUBLIC_KEY_PATH" ]; then
    LOGE "OTA signing key missing; run scripts/generate_ota_key.sh --help"
    exit 1
fi

trap 'rm -rf "$TMP_DIR"' EXIT INT

# https://android.googlesource.com/platform/build/+/refs/tags/android-15.0.0_r1/tools/releasetools/common.py#4042
GENERATE_OP_LIST()
{
    local OP_LIST_FILE="$TMP_DIR/dynamic_partitions_op_list"

    local SUPER_GROUP_NAME
    local SUPER_GROUP_SIZE

    SUPER_GROUP_NAME="$(grep "^super_partition_group" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"
    SUPER_GROUP_SIZE="$(grep "^super_${SUPER_GROUP_NAME}_group_size" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"

    local PARTITION_SIZE=0
    local OCCUPIED_SPACE=0

    {
        echo "# Remove all existing dynamic partitions and groups before applying full OTA"
        echo "remove_all_groups"
        echo "# Add group $SUPER_GROUP_NAME with maximum size $SUPER_GROUP_SIZE"
        echo "add_group $SUPER_GROUP_NAME $SUPER_GROUP_SIZE"
        for p in $PARTITIONS_LIST; do
            if [ -f "$TMP_DIR/$p.img" ]; then
                echo "# Add partition $p to group $SUPER_GROUP_NAME"
                echo "add $p $SUPER_GROUP_NAME"
            fi
        done
        for p in $PARTITIONS_LIST; do
            if [ -f "$TMP_DIR/$p.img" ]; then
                PARTITION_SIZE="$(GET_IMAGE_SIZE "$TMP_DIR/$p.img")"
                echo "# Grow partition $p from 0 to $PARTITION_SIZE"
                echo "resize $p $PARTITION_SIZE"
                OCCUPIED_SPACE=$((OCCUPIED_SPACE + PARTITION_SIZE))
            fi
        done
    } > "$OP_LIST_FILE"

    if [ "$OCCUPIED_SPACE" -gt "$SUPER_GROUP_SIZE" ]; then
        LOGE "OS size ($OCCUPIED_SPACE) is bigger than the target group size ($SUPER_GROUP_SIZE)"
        exit 1
    fi
}

GENERATE_OTA_METADATA()
{
    local PROTO_FILE="$SRC_DIR/external/android-tools/vendor/build/tools/releasetools/ota_metadata.proto"

    local DEVICE
    local RELEASE
    local INCREMENTAL
    local TIMESTAMP
    local SECURITY_PATCH_LEVEL
    local FINGERPRINT

    DEVICE="$(grep "^device" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"
    RELEASE="$(grep "^os_version" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"
    INCREMENTAL="$(grep "^build_incremental" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"
    TIMESTAMP="$(grep "^build_date" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"
    SECURITY_PATCH_LEVEL="$(grep "^security_patch" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"
    FINGERPRINT="$(grep "^source_fingerprint" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"

    mkdir -p "$TMP_DIR/META-INF/com/android"

    # https://android.googlesource.com/platform/build/+/refs/tags/android-15.0.0_r1/tools/releasetools/ota_utils.py#259
    if [ -f "$PROTO_FILE" ]; then
        local MESSAGE

        MESSAGE+="type: BLOCK"
        MESSAGE+=", precondition: {device: \\\"$DEVICE\\\"}"
        MESSAGE+=", postcondition: {device: \\\"$DEVICE\\\""
        MESSAGE+=", build: \\\"$FINGERPRINT\\\""
        MESSAGE+=", build_incremental: \\\"$INCREMENTAL\\\""
        MESSAGE+=", timestamp: $TIMESTAMP"
        MESSAGE+=", sdk_level: \\\"$RELEASE\\\""
        MESSAGE+=", security_patch_level: \\\"$SECURITY_PATCH_LEVEL\\\"}"

        EVAL "protoc --encode=build.tools.releasetools.OtaMetadata --proto_path=\"$(dirname "$PROTO_FILE")\" \"$PROTO_FILE\" <<< \"$MESSAGE\" > \"$TMP_DIR/META-INF/com/android/metadata.pb\"" || exit 1
    fi

    # https://android.googlesource.com/platform/build/+/refs/tags/android-15.0.0_r1/tools/releasetools/ota_utils.py#317
    {
        echo "ota-required-cache=0"
        echo "ota-type=BLOCK"
        echo "post-build=$FINGERPRINT"
        echo "post-build-incremental=$INCREMENTAL"
        echo "post-sdk-level=$RELEASE"
        echo "post-security-patch-level=$SECURITY_PATCH_LEVEL"
        echo "post-timestamp=$TIMESTAMP"
        echo "pre-device=$DEVICE"
    } > "$TMP_DIR/META-INF/com/android/metadata"
}

GENERATE_UPDATER_SCRIPT()
{
    local SCRIPT_FILE="$TMP_DIR/META-INF/com/google/android/updater-script"

    local PARTITION_COUNT=0

    [ -f "$TMP_DIR/vendor.transfer.list" ] && PARTITION_COUNT=$((PARTITION_COUNT + 1))
    [ -f "$TMP_DIR/product.transfer.list" ] && PARTITION_COUNT=$((PARTITION_COUNT + 1))
    [ -f "$TMP_DIR/system_ext.transfer.list" ] && PARTITION_COUNT=$((PARTITION_COUNT + 1))
    [ -f "$TMP_DIR/odm.transfer.list" ] && PARTITION_COUNT=$((PARTITION_COUNT + 1))
    [ -f "$TMP_DIR/vendor_dlkm.transfer.list" ] && PARTITION_COUNT=$((PARTITION_COUNT + 1))
    [ -f "$TMP_DIR/odm_dlkm.transfer.list" ] && PARTITION_COUNT=$((PARTITION_COUNT + 1))
    [ -f "$TMP_DIR/system_dlkm.transfer.list" ] && PARTITION_COUNT=$((PARTITION_COUNT + 1))

    {
        PRINT_ASSERTIONS "$BUILD_INFO" || exit 1

        PRINT_HEADER "$BUILD_INFO" || exit 1

        if $TARGET_USE_DYNAMIC_PARTITIONS; then
            # https://android.googlesource.com/platform/build/+/refs/tags/android-15.0.0_r1/tools/releasetools/common.py#4007
            echo -e "\n# --- Start patching dynamic partitions ---\n"
            echo -e "\n# Update dynamic partition metadata\n"
            echo -n 'assert(update_dynamic_partitions(package_extract_file("dynamic_partitions_op_list")'
            if [ -f "$TMP_DIR/unsparse_super_empty.img" ]; then
                # https://github.com/LineageOS/android_build/commit/98549f6893c3a93057e2d4cdd1015a93e9473b16
                # https://github.com/LineageOS/android_bootable_deprecated-ota/commit/e97be4333bd3824b8561c9637e9e6de28bc29da0
                echo -n ', package_extract_file("unsparse_super_empty.img")'
            fi
            echo    '));'
        fi
        for p in $PARTITIONS_LIST; do
            if [ ! -f "$TMP_DIR/$p.transfer.list" ]; then
                continue
            fi
            $TARGET_USE_DYNAMIC_PARTITIONS && echo -e "\n# Patch partition $p\n"
            echo -n 'ui_print("Patching '
            echo -n "$p image unconditionally..."
            echo    '");'
            if [[ "$p" == "system" ]]; then
                echo -n 'show_progress(0.'
                echo -n "$(bc -l <<< "9 - $PARTITION_COUNT")"
                echo    '00000, 0);'
            else
                echo    'show_progress(0.100000, 0);'
            fi
            echo -n "block_image_update("
            GET_DEVICE_FROM_MOUNTPOINT "/$p"
            echo -n ', package_extract_file("'
            echo -n "$p.transfer.list"
            echo -n '"), "'
            echo -n "$p.new.dat"
            [ -f "$TMP_DIR/$p.new.dat.br" ] && echo -n ".br"
            echo -n '", "'
            echo -n "$p.patch.dat"
            echo    '") ||'
            echo -n '  abort("'
            [[ "$p" == "system" ]] && echo -n "E1001" || echo -n "E2001"
            echo -n ": Failed to update $p image."
            echo    '");'
        done
        $TARGET_USE_DYNAMIC_PARTITIONS && echo -e "\n# --- End patching dynamic partitions ---\n"

        for b in $KERNEL_BINS; do
            if [ -f "$TMP_DIR/$b.img" ]; then
                echo -n 'ui_print("Full Patching '
                echo -n "$b.img img..."
                echo    '");'
                echo -n 'package_extract_file("'
                echo -n "$b.img"
                echo -n '", '
                GET_DEVICE_FROM_MOUNTPOINT "/$b"
                echo    ");"
            fi
        done
        if [ -f "$TMP_DIR/boot.img" ]; then
            echo    'ui_print("Installing boot image...");'
            echo -n 'package_extract_file("boot.img", '
            GET_DEVICE_FROM_MOUNTPOINT "/boot"
            echo    ");"
        fi

        echo    'show_progress(0.100000, 10);'

        if [ -f "$SRC_DIR/target/$TARGET_CODENAME/installer/install-end.edify" ]; then
            cat "$SRC_DIR/target/$TARGET_CODENAME/installer/install-end.edify"
        fi

        echo    'set_progress(1.000000);'

        PRINT_SEPARATOR
        echo    'ui_print(" ");'
    } > "$SCRIPT_FILE"
}
# ]

if [ "$#" != "2" ]; then
    echo "Usage: build_full_ota_zip <target-files zip or directory> <output>" >&2
    exit 1
fi

TARGET_ZIP="$1"
OUTPUT_FILE="$2"

if [ -d "$TARGET_ZIP" ]; then
    # Consume the freshly generated staging directory without copying or
    # compressing its partition images into an intermediate archive.
    if [ ! -f "$TARGET_ZIP/build_info.txt" ] || [ -e "$TARGET_ZIP/META-INF" ]; then
        LOGE "Invalid target-files directory: $TARGET_ZIP"
        exit 1
    fi
    TMP_DIR="$(realpath "$TARGET_ZIP")"
else
    if ! unzip -l "$TARGET_ZIP" | grep -q "build_info.txt" || unzip -l "$TARGET_ZIP" | grep -q "META-INF"; then
        LOGE "File not valid: ${TARGET_ZIP//$SRC_DIR\//}"
        exit 1
    fi

    [ -d "$TMP_DIR" ] && rm -rf "$TMP_DIR"
    mkdir -p "$TMP_DIR"
    LOG "- Extracting target files"
    EVAL "unzip -o \"$TARGET_ZIP\" -d \"$TMP_DIR\"" || exit 1
fi
mkdir -p "$TMP_DIR/META-INF/com/google/android"
cp -a "$SRC_DIR/prebuilts/bootable/deprecated-ota/updater" "$TMP_DIR/META-INF/com/google/android/update-binary"

BUILD_INFO="$(cat "$TMP_DIR/build_info.txt")"
rm -f "$TMP_DIR/build_info.txt"

TARGET_CODENAME="$(grep "^device" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"
if [ ! -d "$SRC_DIR/target/$TARGET_CODENAME" ]; then
    LOGE "Folder not found: target/$TARGET_CODENAME"
    exit 1
fi

TARGET_USE_DYNAMIC_PARTITIONS="$(grep "^use_dynamic_partitions" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"
TARGET_USE_AB_PARTITIONS="$(grep "^use_ab_partitions" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"
[ -z "$TARGET_USE_AB_PARTITIONS" ] && TARGET_USE_AB_PARTITIONS="false"

if $TARGET_USE_AB_PARTITIONS; then
    DG_DIR="$TOOLS_DIR/delta_generator"
    DG_BIN="$DG_DIR/delta_generator_x86_64"
    if [ ! -x "$DG_BIN" ]; then
        LOG "- Fetching delta_generator host tool"
        rm -rf "$DG_DIR"
        mkdir -p "$DG_DIR"
        EVAL "git init -q \"$DG_DIR\"" || exit 1
        EVAL "git -C \"$DG_DIR\" remote add origin https://github.com/snowwolf725/Payload_Repack_Tool.git" || exit 1
        EVAL "git -C \"$DG_DIR\" sparse-checkout set --no-cone /bin" || exit 1
        EVAL "git -C \"$DG_DIR\" fetch -q --depth=1 origin 1f2d0353a7ae077bbe89fac604057b3c327e9ce9" || exit 1
        EVAL "git -C \"$DG_DIR\" checkout -q FETCH_HEAD" || exit 1
        mv -f "$DG_DIR/bin/"* "$DG_DIR/"
        rm -rf "${DG_DIR:?}/.git" "${DG_DIR:?}/bin"
        chmod +x "$DG_BIN"
    fi

    AB_DYN_PARTS=""
    AB_PART_NAMES=""
    AB_PART_FILES=""
    AB_TOTAL_SIZE=0
    SUPER_GROUP_NAME="$(grep "^super_partition_group" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"
    SUPER_GROUP_SIZE="$(grep "^super_${SUPER_GROUP_NAME}_group_size" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"
    AB_TIMESTAMP="$(grep "^build_date" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"

    for p in $PARTITIONS_LIST; do
        [ ! -f "$TMP_DIR/$p.img" ] && continue

        if IS_SPARSE_IMAGE "$TMP_DIR/$p.img"; then
            LOG "- Unsparsing $p.img"
            EVAL "simg2img \"$TMP_DIR/$p.img\" \"$TMP_DIR/$p.raw.img\"" || exit 1
            mv -f "$TMP_DIR/$p.raw.img" "$TMP_DIR/$p.img"
        fi

        PART_SIZE="$(stat -c "%s" "$TMP_DIR/$p.img")"
        AB_TOTAL_SIZE=$((AB_TOTAL_SIZE + PART_SIZE))
        AB_DYN_PARTS+="${AB_DYN_PARTS:+ }${p}"
        AB_PART_NAMES+="${AB_PART_NAMES:+:}${p}"
        AB_PART_FILES+="${AB_PART_FILES:+:}${TMP_DIR}/${p}.img"
        rm -f "$TMP_DIR/$p.map"
    done

    if [ -n "$SUPER_GROUP_SIZE" ] && [ "$AB_TOTAL_SIZE" -gt "$SUPER_GROUP_SIZE" ]; then
        LOGE "OS size ($AB_TOTAL_SIZE) is bigger than the target group size ($SUPER_GROUP_SIZE)"
        exit 1
    fi

    for b in boot $KERNEL_BINS; do
        [ ! -f "$TMP_DIR/$b.img" ] && continue
        AB_PART_NAMES+="${AB_PART_NAMES:+:}${b}"
        AB_PART_FILES+="${AB_PART_FILES:+:}${TMP_DIR}/${b}.img"
    done

    {
        echo "super_partition_groups=$SUPER_GROUP_NAME"
        echo "super_${SUPER_GROUP_NAME}_group_size=$SUPER_GROUP_SIZE"
        echo "super_${SUPER_GROUP_NAME}_partition_list=$AB_DYN_PARTS"
    } > "$TMP_DIR/dynamic_partitions_info.txt"

    LOG "- Generating A/B payload.bin ($AB_PART_NAMES)"
    EVAL "LD_LIBRARY_PATH=\"$DG_DIR\" \"$DG_BIN\" \
        --major_version=2 \
        --minor_version=0 \
        --out_file=\"$TMP_DIR/unsigned_payload.bin\" \
        --partition_names=\"$AB_PART_NAMES\" \
        --new_partitions=\"$AB_PART_FILES\" \
        --dynamic_partition_info_file=\"$TMP_DIR/dynamic_partitions_info.txt\" \
        --max_timestamp=\"$AB_TIMESTAMP\"" || exit 1

    # Free raw partition images immediately before signing/zipping
    for p in $PARTITIONS_LIST boot $KERNEL_BINS; do
        rm -f "$TMP_DIR/$p.img"
    done
    rm -f "$TMP_DIR/dynamic_partitions_info.txt"

    LOG "- Signing A/B payload.bin"
    if openssl pkcs8 -inform DER -nocrypt -in "$PRIVATE_KEY_PATH" -out "$TMP_DIR/ota_key.pem" 2>/dev/null; then
        :
    else
        cp "$PRIVATE_KEY_PATH" "$TMP_DIR/ota_key.pem"
    fi
    KEY_BITS="$(openssl pkey -in "$TMP_DIR/ota_key.pem" -text -noout | sed -n 's/.*(\([0-9]*\) bit.*/\1/p' | head -n 1)"
    SIG_SIZE=$((KEY_BITS / 8))

    EVAL "LD_LIBRARY_PATH=\"$DG_DIR\" \"$DG_BIN\" \
        --in_file=\"$TMP_DIR/unsigned_payload.bin\" \
        --signature_size=\"$SIG_SIZE\" \
        --out_metadata_hash_file=\"$TMP_DIR/meta_hash.bin\" \
        --out_hash_file=\"$TMP_DIR/payload_hash.bin\"" || exit 1

    EVAL "openssl pkeyutl -sign -inkey \"$TMP_DIR/ota_key.pem\" -pkeyopt digest:sha256 -in \"$TMP_DIR/meta_hash.bin\" -out \"$TMP_DIR/meta_sig.bin\"" || exit 1
    EVAL "openssl pkeyutl -sign -inkey \"$TMP_DIR/ota_key.pem\" -pkeyopt digest:sha256 -in \"$TMP_DIR/payload_hash.bin\" -out \"$TMP_DIR/payload_sig.bin\"" || exit 1

    EVAL "LD_LIBRARY_PATH=\"$DG_DIR\" \"$DG_BIN\" \
        --in_file=\"$TMP_DIR/unsigned_payload.bin\" \
        --out_file=\"$TMP_DIR/payload.bin\" \
        --signature_size=\"$SIG_SIZE\" \
        --metadata_signature_file=\"$TMP_DIR/meta_sig.bin\" \
        --payload_signature_file=\"$TMP_DIR/payload_sig.bin\"" || exit 1

    EVAL "LD_LIBRARY_PATH=\"$DG_DIR\" \"$DG_BIN\" \
        --in_file=\"$TMP_DIR/payload.bin\" \
        --properties_file=\"$TMP_DIR/payload_properties.txt\"" || exit 1

    rm -f "$TMP_DIR/unsigned_payload.bin" "$TMP_DIR/ota_key.pem" \
        "$TMP_DIR/meta_hash.bin" "$TMP_DIR/payload_hash.bin" \
        "$TMP_DIR/meta_sig.bin" "$TMP_DIR/payload_sig.bin"

    LOG "- Generating build_info.txt"
    PRINT_BUILD_INFO "$BUILD_INFO" > "$TMP_DIR/build_info.txt" || exit 1

    LOG "- Generating OTA metadata"
    GENERATE_OTA_METADATA
    sed -i 's/^ota-type=BLOCK$/ota-type=AB/' "$TMP_DIR/META-INF/com/android/metadata"
    rm -f "$TMP_DIR/META-INF/com/android/metadata.pb"

    LOG "- Creating A/B OTA zip (STORE)"
    EVAL "rm -f \"$TMP_DIR/rom.zip\"" || exit 1
    EVAL "cd \"$TMP_DIR\" && 7z a -tzip -mx=0 -mmt=$(nproc) \"$TMP_DIR/rom.zip\" -r * -x!rom.zip" || exit 1

    if ! $DEBUG || $ROM_IS_OFFICIAL || ${ROM_OTA_ENABLED:-false}; then
        LOG "- Signing zip"
        EVAL "signapk -w \"$PUBLIC_KEY_PATH\" \"$PRIVATE_KEY_PATH\" \"$TMP_DIR/rom.zip\" \"$OUTPUT_FILE\"" || exit 1
        rm -f "$TMP_DIR/rom.zip"
    else
        mv -f "$TMP_DIR/rom.zip" "$OUTPUT_FILE"
    fi

    exit 0
fi

if $TARGET_USE_DYNAMIC_PARTITIONS; then
    LOG "- Generating dynamic_partitions_op_list"
    GENERATE_OP_LIST
fi

for p in $PARTITIONS_LIST; do
    if [ ! -f "$TMP_DIR/$p.img" ]; then
        continue
    fi

    LOG "- Converting $p.img to $p.new.dat"
    EVAL "img2sdat -o \"$TMP_DIR\" --tgt-block-map \"$TMP_DIR/$p.map\" \"$TMP_DIR/$p.img\"" || exit 1
    rm -f "$TMP_DIR/$p.img" "$TMP_DIR/$p.map"

    if ! $DEBUG; then
        LOG "- Compressing $p.new.dat"
        # https://android.googlesource.com/platform/build/+/refs/tags/android-15.0.0_r1/tools/releasetools/common.py#3585
        EVAL "brotli --quality=6 --output=\"$TMP_DIR/$p.new.dat.br\" \"$TMP_DIR/$p.new.dat\"" || exit 1
        rm -f "$TMP_DIR/$p.new.dat"
    fi
done

LOG "- Generating updater-script"
GENERATE_UPDATER_SCRIPT

LOG "- Generating build_info.txt"
PRINT_BUILD_INFO "$BUILD_INFO" > "$TMP_DIR/build_info.txt" || exit 1

LOG "- Generating OTA metadata"
GENERATE_OTA_METADATA

if [ -d "$SRC_DIR/target/$TARGET_CODENAME/installer/root" ]; then
    LOG "- Copying target custom install files"
    EVAL "cp -a \"$SRC_DIR/target/$TARGET_CODENAME/installer/root/\"* \"$TMP_DIR\"" || exit 1
fi

if [ -f "$SRC_DIR/target/$TARGET_CODENAME/installer/customize.sh" ]; then
    LOG_STEP_IN "- Running target custom install script"
    (
    . "$SRC_DIR/target/$TARGET_CODENAME/installer/customize.sh"
    ) || exit 1
    LOG_STEP_OUT
fi

LOG "- Creating zip"
EVAL "rm -f \"$TMP_DIR/rom.zip\"" || exit 1
# https://android.googlesource.com/platform/build/+/refs/tags/android-15.0.0_r1/tools/releasetools/common.py#3601
# https://android.googlesource.com/platform/build/+/refs/tags/android-15.0.0_r1/tools/releasetools/common.py#3609
# https://android.googlesource.com/platform/build/+/refs/tags/android-15.0.0_r1/tools/releasetools/ota_utils.py#184
# https://android.googlesource.com/platform/build/+/refs/tags/android-15.0.0_r1/tools/releasetools/ota_utils.py#186
EVAL "cd \"$TMP_DIR\" && 7z a -tzip -mx=0 -mmt=$(nproc) $TMP_DIR/rom.zip -r *.patch.dat -ir!META-INF/com/android/* -i!*.new.dat.br" || exit 1
EVAL "cd \"$TMP_DIR\" && 7z a -tzip -mx=3 -mmt=$(nproc) $TMP_DIR/rom.zip -r * -xr!META-INF/com/android/* -x!*.new.dat.br -x!*.patch.dat -x!rom.zip" || exit 1

if ! $DEBUG || $ROM_IS_OFFICIAL || ${ROM_OTA_ENABLED:-false}; then
    LOG "- Signing zip"
    EVAL "signapk -w \"$PUBLIC_KEY_PATH\" \"$PRIVATE_KEY_PATH\" \"$TMP_DIR/rom.zip\" \"$OUTPUT_FILE\"" || exit 1
    rm -f "$TMP_DIR/rom.zip"
else
    mv -f "$TMP_DIR/rom.zip" "$OUTPUT_FILE"
fi

exit 0
