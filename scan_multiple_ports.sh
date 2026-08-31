#!/bin/bash

ALLOWLIST_BASE=$1
PORTS_FILE=$2
if [ $# -ne 2 ]; then
    echo "Usage: $0 <allowlist_file> <ports_file>"
    exit 1
fi

# Read ports from file into an array
PORTS=()
while IFS= read -r line; do
    PORTS+=("$line")
done < "$PORTS_FILE"

ALLOWLIST_FILENAME=$(basename "${ALLOWLIST_BASE}")

mkdir -p shared_dir

for PORT_NO in "${PORTS[@]}"; do
    echo "Scanning port:${PORT_NO}..."
    cp "${ALLOWLIST_BASE}" shared_dir/allowlist_${PORT_NO}_${ALLOWLIST_FILENAME}.txt
    ./process_blocklist.sh "${PORT_NO}"
    ./scan.sh -p "${PORT_NO}" -B 50M
    ./transfer_to_objstore.sh "${PORT_NO}" tcp-anycast
done
