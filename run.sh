#!/bin/bash

PORT_NO=$1
mkdir -p shared_dir

./run_allowlist.sh "${PORT_NO}"

./process_blocklist.sh "${PORT_NO}"

./scan.sh -p "${PORT_NO}" -B 30M

./transfer_to_objstore.sh "${PORT_NO}"
