#!/bin/bash

if [ $# -ne 2 ]; then
    echo "Usage: $0 <allowlist_file> <protocol_version=v4|v6>"
    exit 1
fi

case "$2" in
    v4)
        ZMAP_PATH="${HOME}/bin/zmap/sbin"
        ;;
    v6)
        ZMAP_PATH="${HOME}/bin/zmapv6/sbin"
        ;;
    *)
        echo "Usage: $0 <allowlist_file> <protocol_version=v4|v6>"
        exit 1
        ;;
esac

MYIP=$(curl ifconfig.me)
ALLOWLIST=$1
PROTOCOL_VERSION=$2
TIMESTAMP=$(TZ=":UTC" date '+%Y%m%d%H%M%S')
declare -a PORTS=(
"21"
"53"
"80"
"3306"
"143"
"5432"
"6379"
"1445"
"27017"
"389"
"9801"
"587"
"25"
"443"
"9042"
"3269"
"22"
"110"
"6599"
"636"
"3268"
"465"
"993"
"1433"
"8432"
"995"
)

for port in "${PORTS[@]}"; do
    SCAN_OUTPUT="zmap_output_${port}_${TIMESTAMP}.txt"
    TIME_OUTPUT="time_${port}_${TIMESTAMP}.txt"

    if [ "${PROTOCOL_VERSION}" == "v4" ]; then
        echo "Scanning port ${port} for ${PROTOCOL_VERSION} from ${MYIP}..."
        { time sudo ${ZMAP_PATH}/zmap -B 30M -p ${port} -w "${ALLOWLIST}" -o shared_dir/zmap_${port}_${TIMESTAMP}_${PROTOCOL_VERSION}.csv -O csv --output-filter="success=1 && repeat=0" --seed=1234 &> shared_dir/"${SCAN_OUTPUT}"; } 2> shared_dir/"${TIME_OUTPUT}"
    else  # zmapv6 here
        echo "Scanning port ${port} for ${PROTOCOL_VERSION} from ${MYIP}..."
        { time sudo ${ZMAP_PATH}/zmap -d -M ipv6_tcp_synscan --ipv6-source-ip ${MYIP} --ipv6-target-file "${ALLOWLIST}" -B 30M -p ${port} -o shared_dir/zmap_${port}_${TIMESTAMP}_${PROTOCOL_VERSION}.csv -O csv --output-filter="success=1 && repeat=0" --seed=1234 &> shared_dir/"${SCAN_OUTPUT}"; } 2> shared_dir/"${TIME_OUTPUT}"
    fi
    exit
done
