#!/bin/bash

PORT_NO=$1

DAY_TIMESTAMP=$(TZ=":UTC" date '+%Y%m%d%H%M%S')
ALLOWLIST_FILENAME="shared_dir/allowlist_${PORT_NO}_${DAY_TIMESTAMP}.txt"

# below requires pyasn python module
pyasn_util_download.py --latest
RIB=$(ls rib.*.bz2)
pyasn_util_convert.py --single "${RIB}" allowlist.dat
awk -F" " '/^[^;]/ {print $1}' allowlist.dat > "${ALLOWLIST_FILENAME}"
