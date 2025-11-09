#!/bin/bash
echo "=== 当前所有外部 TCP/UDP 连接（含 IP + 端口 + 进程 + 地理位置）==="
echo

# 1. 列出所有 ESTABLISHED 连接 + 进程名
ss -tunap | grep ESTAB | awk '{
    gsub(/.*users:\(\("/, "", $7);
    gsub(/\".*$/, "", $7);
    split($5, local, ":");
    split($6, remote, ":");
    printf "%-15s %-8s → %-15s %-5s  %-25s %s\n", 
           substr($5, 1, index($5,":")-1), local[length(local)],
           substr($6, 1, index($6,":")-1), remote[length(remote)],
           $7, $1
}'

echo -e "\n=== 按 IP 统计连接数（Top 10）==="
ss -tn | grep ESTAB | awk '{print $5}' | cut -d: -f1 | sort | uniq -c | sort -nr | head -10

echo -e "\n=== 尝试识别地理位置（需安装 geoiplookup）==="
which geoiplookup &>/dev/null || { echo "安装中..."; apt-get update && apt-get install -y geoip-bin &>/dev/null || yum install -y geoip &>/dev/null; }
ss -tn | grep ESTAB | awk '{print $5}' | cut -d: -f1 | sort -u | head -5 | while read ip; do
    loc=$(geoiplookup $ip 2>/dev/null | grep "GeoIP" | head -1 | awk -F': ' '{print $2}')
    [ -z "$loc" ] && loc="Unknown"
    printf "%-15s → %s\n" "$ip" "$loc"
done