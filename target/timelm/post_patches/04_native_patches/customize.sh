# 1. libsec-ims.so: force SAE VoLTE (tbz -> nop)
HEX_PATCH "$WORK_DIR/system/system/lib64/libsec-ims.so" \
    "87250f94c0010036e0e2ff90" \
    "87250f941f2003d5e0e2ff90"

# 2. vold: skip ,time_offset=%d in Exfat::DoMount for Linux 4.19 compatibility
HEX_PATCH "$WORK_DIR/system/system/bin/vold" \
    "d902082ae0031faa095c019400e4006f" \
    "d902082ab3a300d12000001400e4006f"

# 3. libinputflinger.so: sec_touchscreen -> touch_dev (DeX touchpad support)
HEX_PATCH "$WORK_DIR/system/system/lib64/libinputflinger.so" \
    "202573007365635f746f75636873637265656e00546f75" \
    "20257300746f7563685f64657600000000000000546f75"

# 4. libqti-perfd-client_system.so: stub missing QTI perf daemon calls (mov w0, #0; ret)
if $TARGET_OS_BUILD_SYSTEM_EXT_PARTITION; then
    PERFD_LIB="$WORK_DIR/system_ext/lib64/libqti-perfd-client_system.so"
else
    PERFD_LIB="$WORK_DIR/system/system/system_ext/lib64/libqti-perfd-client_system.so"
fi
HEX_PATCH "$PERFD_LIB" "2dffff973f2303d5ff0302d1fd7b06a9" "2dffff9700008052c0035fd6fd7b06a9"
HEX_PATCH "$PERFD_LIB" "60faff973f2303d5ff4302d1fd7b05a9" "60faff9700008052c0035fd6fd7b05a9"
HEX_PATCH "$PERFD_LIB" "24e6ff973f2303d5ff0303d1fd7b08a9" "24e6ff9700008052c0035fd6fd7b08a9"
unset PERFD_LIB

# 5. eris: redirect DT_NEEDED libsecril-client.so -> liberis_secril.so
HEX_PATCH "$WORK_DIR/system/system/bin/eris" \
    "006c696273656372696c2d636c69656e742e736f006c6962" \
    "006c6962657269735f73656372696c2e736f0000006c6962"
