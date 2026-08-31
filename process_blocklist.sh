#!/bin/bash

PORT=$1

BLOCKLIST="blocklist.txt"
CLEAN_BLOCKLIST="blocklist_${PORT}.txt"

awk -F'[:# ]' -v port="${PORT}" '{
    if ($2 == "")
        print $1, "  #", $5;
    else if ($2 == port)
        print $1, "  #", $6;
}' < "${BLOCKLIST}" > "${CLEAN_BLOCKLIST}"
