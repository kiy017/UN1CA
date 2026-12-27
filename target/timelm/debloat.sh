# Copyright (c) 2026 UN1CA Contributors
# SPDX-License-Identifier: GPL-3.0-or-later

# Debloat list for LG V60 ThinQ 5G (timelm)
# - Add entries inside the specific partition containing that file (<PARTITION>_DEBLOAT+="")
# - DO NOT add the partition name at the start of any entry
# - DO NOT add a slash at the start of any entry

# Samsung Camera requires proprietary Samsung UNIHAL (replaced by LGCameraApp)
SYSTEM_DEBLOAT+="
system/priv-app/SamsungCamera
"

# Unsupported Qualcomm sample app
SYSTEM_EXT_DEBLOAT+="
priv-app/screenunderstanding
"
