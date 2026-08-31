#!/bin/bash

PORT_NO=$1
DATASET=$2  # dataset=default (TCP scans), dataset=udp (UDP scans), dataset=quic (QUIC scans), dataset=tcp-anycast (tcp on anycast prefixes)
VP=$3  # vantage point. Format: country_alpha2-city_alpha3, e.g., nl-ens

if [ $# -lt 1 ] || [ $# -gt 3 ]; then
    echo "Usage: $0 <port_no> [dataset] [vantage_point]"
    exit 1
fi

if [ -z "${DATASET}" ]; then
    DATASET="default"
fi
if [ -z "${VP}" ]; then
    VP="nl-ens"
fi

SCANFILE=$(basename "$(find shared_dir/ -iname "zmap_${PORT_NO}_*.csv" | sort | tail -1)")
F=$(basename "$(find shared_dir/ -iname "parameters_${PORT_NO}_*.txt" | sort | tail -1)")
YEAR=$(echo "${F}" | grep -Eo '[[:digit:]]{14}' | cut -c1-4)
MONTH=$(echo "${F}" | grep -Eo '[[:digit:]]{14}' | cut -c5-6)
DAY=$(echo "${F}" | grep -Eo '[[:digit:]]{14}' | cut -c7-8)
ALIAS_NAME="zmap-write"
SCAN_OBJSTORE_PATH="${ALIAS_NAME}/catrin/measurements/tool=zmap/dataset=${DATASET}/vp=${VP}/port=${PORT_NO}/year=${YEAR}/month=${MONTH}/day=${DAY}"
ARTIFACT_OBJSTORE_PATH="${ALIAS_NAME}/catrin/artefacts/tool=zmap/dataset=${DATASET}/vp=${VP}/port=${PORT_NO}/year=${YEAR}/month=${MONTH}/day=${DAY}"

if [[ -n ${SCANFILE} ]]; then
    echo "Moving file from shared_dir/${SCANFILE} to ${SCAN_OBJSTORE_PATH}/${SCANFILE}"
    #podman run --network=host -it --rm -v "$(pwd)"/shared_dir:/root/shared_dir mc mv shared_dir/"${SCANFILE}" "${SCAN_OBJSTORE_PATH}/${SCANFILE}"
    mc mv shared_dir/"${SCANFILE}" "${SCAN_OBJSTORE_PATH}/${SCANFILE}"
fi

for filepath in shared_dir/*.txt; do
    filename=$(echo "${filepath}" | awk -F'/' '{print $2}')
    echo "Moving file from ${filepath} to ${ARTIFACT_OBJSTORE_PATH}/${filename}"
    #podman run --network=host -it --rm -v "$(pwd)"/shared_dir:/root/shared_dir mc mv "${filepath}" "${ARTIFACT_OBJSTORE_PATH}/${filename}"
    mc mv "${filepath}" "${ARTIFACT_OBJSTORE_PATH}/${filename}"
done
