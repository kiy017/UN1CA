# Copyright (c) 2026 UN1CA Contributors
# SPDX-License-Identifier: GPL-3.0-or-later

# Debloat list for LG V60 ThinQ 5G (timelm)
# - Add entries inside the specific partition containing that file (<PARTITION>_DEBLOAT+="")
# - DO NOT add the partition name at the start of any entry
# - DO NOT add a slash at the start of any entry

# Samsung Camera requires proprietary Samsung UNIHAL (replaced by LGCameraApp)
# fabric_crypto requires Samsung-only FKeymaster HAL (SIGABRT loop on non-Samsung)
# NetworkDiagnostic requires Samsung RIL/netdiag daemon (ANR loop on LG RIL)
SYSTEM_DEBLOAT+="
system/etc/init/fabric_crypto.rc
system/priv-app/NetworkDiagnostic
system/priv-app/SamsungCamera
"

# Unsupported Qualcomm sample/telemetry apps (QCC ANR loop on timelm)
SYSTEM_EXT_DEBLOAT+="
app/QCC
priv-app/screenunderstanding
"
