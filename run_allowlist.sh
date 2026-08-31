#!/bin/bash

PORT_NO=$1

DAY_TIMESTAMP=$(TZ=":UTC" date '+%Y%m%d%H%M%S')
OUTPUT_FILE="shared_dir/allowlist_output_${PORT_NO}_${DAY_TIMESTAMP}.txt"

mkdir -p shared_dir
docker run --network=host --rm -v "$(pwd)"/shared_dir:/root/shared_dir allowlist "${PORT_NO}" &> "${OUTPUT_FILE}"
