#!/bin/bash

function show_help() {
    echo "
    Usage: ${0} [-h|--help] <-p PORTNO> <-B BANDWIDTH>
        Internet-wide scan script.

        -h|--help           display this help and exit
        -p PORTNO           port number to scan
        -B BANDWIDTH        bandwidth to run zmap with. E.g. -B 10M
    " 1>&2;
    exit "$1"
}

# https://stackoverflow.com/questions/192249/how-do-i-parse-command-line-arguments-in-bash
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help 0
            ;;
        -p)
            PORT_NO="$2"
            shift
            shift
            ;;
        -B)
            BANDWIDTH="$2"
            shift
            shift
            ;;
        *)
            shift
            ;;
    esac
done

if [ -z "${PORT_NO}" ] || [ -z "${BANDWIDTH}" ]; then
    show_help 2
fi

TIMESTAMP=$(TZ=":UTC" date '+%Y%m%d%H%M%S')
EXTENSION="csv"  # json
FILENAME="zmap_${PORT_NO}_${TIMESTAMP}.${EXTENSION}"
TIME_OUTPUT="time_${PORT_NO}_${TIMESTAMP}.txt"
ALLOWLIST=$(basename "$(find shared_dir/ -iname "allowlist_${PORT_NO}_*.txt" | sort | tail -1)")
BLOCKLIST="blocklist_${PORT_NO}_${TIMESTAMP}.txt"
BLOCKLIST_NOTS="blocklist_${PORT_NO}.txt"
PARAMETERS_OUTPUT="parameters_${PORT_NO}_${TIMESTAMP}.txt"
SCAN_ERROR="error_${PORT_NO}_${TIMESTAMP}.txt"
SCAN_OUTPUT="zmap_output_${PORT_NO}_${TIMESTAMP}.txt"

echo "Starting to scan..."
PARAMETERS="Parameters:
Bandwidth: ${BANDWIDTH}
Port number: ${PORT_NO}
Saved extension: ${EXTENSION}
Output file: shared_dir/${FILENAME}
Allowlist: shared_dir/${ALLOWLIST}
Blocklist: shared_dir/${BLOCKLIST}
Seed: 1234"

echo "${PARAMETERS}" > "shared_dir/${PARAMETERS_OUTPUT}"
mv "${BLOCKLIST_NOTS}" "shared_dir/${BLOCKLIST}"

# scanning command
# --output-filter="a filter for only successful, non-duplicate responses" - zmap man page
{ time \
    docker run --network=host --rm --cap-add=NET_RAW -v "$(pwd)"/shared_dir:/root/shared_dir \
    zmap -b shared_dir/"${BLOCKLIST}" -B "${BANDWIDTH}" -p "${PORT_NO}" -w shared_dir/"${ALLOWLIST}" \
         -o shared_dir/"${FILENAME}" -O "${EXTENSION}" --output-filter="success=1 && repeat=0" \
         --seed=1234 2> shared_dir/"${SCAN_ERROR}" > shared_dir/"${SCAN_OUTPUT}";
} 2> shared_dir/"${TIME_OUTPUT}"
ret=$?
echo "Scan finished!"

if [ $ret != 0 ]; then
    E=$(cat shared_dir/"${SCAN_ERROR}")
    T=$(cat shared_dir/"${TIME_OUTPUT}")
    BODY="The zmap scan failed with ${ret} error code. The file ${FILENAME} might not have been 
         generated and hence, not uploaded to online storage. Scan parameters: 
         bandwidth=${BANDWIDTH}, port=${PORT_NO}, allowlist=${ALLOWLIST}, seed=1234. 
         Error: ${E}. Time: ${T}"
    SUBJECT="Zmap scan error at ${TIMESTAMP}"
    RECIPIENT="scan-notification@internet-transparency.org"
    docker run --rm mail bash -c "echo \"${BODY}\" | mutt -s \"${SUBJECT}\" ${RECIPIENT}"
fi
