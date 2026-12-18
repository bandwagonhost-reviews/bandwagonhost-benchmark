#!/bin/bash
# 搬瓦工 VPS 跑分脚本：CPU、内存、硬盘、下载，约 5 分钟跑完。
# 用法：bash bench.sh            全部跑
#       bash bench.sh download   只测下载
# 只读测试：硬盘测试会临时写一个 1 GB 文件，测完删除；不改系统设置，不上传任何结果。
# 每项只跑几十秒：搬瓦工服务条款的公平使用一节限制“一小时平均 CPU”，20G 套餐是一个核的 50%，几分钟的测试不会超。
set -u
need(){ command -v "$1" >/dev/null 2>&1 || { echo "缺少 $1。AlmaLinux / Rocky：dnf install -y epel-release && dnf install -y sysbench fio；Debian / Ubuntu：apt install -y sysbench fio"; exit 1; }; }
download(){
  echo "## 下载速度（从各地公开测速文件下 100MB，单线程，最多 30 秒）"
  for u in "洛杉矶|https://lax-ca-us-ping.vultr.com/vultr.com.100MB.bin" "新泽西|https://nj-us-ping.vultr.com/vultr.com.100MB.bin" "法兰克福|https://fra-de-ping.vultr.com/vultr.com.100MB.bin" "东京|https://hnd-jp-ping.vultr.com/vultr.com.100MB.bin" "新加坡|https://sgp-ping.vultr.com/vultr.com.100MB.bin"; do
    n=${u%%|*}; url=${u#*|}; r=$(curl -s -o /dev/null --max-time 30 -w '%{http_code} %{size_download} %{time_total} %{speed_download}' "$url"); set -- $r
    echo "$n：HTTP $1，下了 $(python3 -c "print(round($2/1048576,1))") MB，用时 $(python3 -c "print(round($3,1))") 秒，平均 $(python3 -c "print(round($4/1048576,1))") MB/s"
  done
}
if [ "${1:-}" = "download" ]; then download; exit 0; fi
need sysbench; need fio; need python3
echo "## 机器"; echo "CPU 型号：$(lscpu | sed -n 's/^Model name:[ ]*//p')"; echo "核数：$(nproc)"; free -m | awk 'NR==2{print "内存（MB）：" $2}'; df -h / | awk 'NR==2{print "硬盘：" $2 "，已用 " $3}'
echo "系统：$(. /etc/os-release; echo $PRETTY_NAME)，内核 $(uname -r)"; echo "sysbench：$(sysbench --version)；fio：$(fio --version)"
echo; echo "## CPU（sysbench cpu，质数上限 20000，各 30 秒）"
for t in $(printf "%s\n" 1 "$(nproc)" | sort -un); do echo "线程 $t：$(sysbench cpu --cpu-max-prime=20000 --threads=$t --time=30 run | sed -n 's/^ *events per second: *//p') 次/秒"; done
echo; echo "## 内存（sysbench memory，1K 块，写 10 GB）"
sysbench memory --memory-block-size=1K --memory-total-size=10G --threads=1 run | grep -E 'transferred' | sed 's/^ *//'
echo; echo "## 硬盘（fio，直接读写，1 GB 测试文件，各 30 秒）"
F=$HOME/fio-bench.tmp; trap 'rm -f "$F"' EXIT
run(){ fio --name=$1 --filename=$F --size=1G --direct=1 --ioengine=libaio --rw=$2 --bs=$3 --iodepth=$4 --numjobs=1 --runtime=30 --time_based --group_reporting --output-format=json 2>/dev/null | python3 -c "
import sys,json; j=json.load(sys.stdin)['jobs'][0]; k='read' if j['read']['io_bytes']>0 else 'write'; x=j[k]
print('$1：', round(x['bw']/1024,1), 'MB/s，', round(x['iops']), 'IOPS')"; }
run 4K随机读 randread 4k 64; run 4K随机写 randwrite 4k 64; run 1M顺序读 read 1M 16; run 1M顺序写 write 1M 16
rm -f "$F"; echo "测试文件已删除：$([ -e "$F" ] && echo 否 || echo 是)"
echo; download
