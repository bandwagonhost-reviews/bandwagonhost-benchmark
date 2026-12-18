# 搬瓦工评测脚本和实测数据：一条命令测 CPU、内存、硬盘和下载

**这个仓库是搬瓦工（BandwagonHost）VPS 的跑分脚本和一台测试机的实测数据：`bench.sh` 约 5 分钟跑完 CPU、内存、硬盘和下载，`results/` 里是洛杉矶普通线路测试机的原样输出，和 ITDOG 全国 289 个检测点的延迟表。** 还没买的，[40G CN2 GIA-E](https://www.bwg-cn88.com/9.html?f=gh-review-bench)（$89.99/季）走 CN2 GIA 线路。

- 只用 sysbench、fio、curl 和 python3，不上传任何结果，不改系统设置
- 硬盘测试临时写一个 1 GB 文件，脚本结束（包括中途按 Ctrl+C）都会删掉
- 测试机：20G KVM PROMO，洛杉矶 DC2 AO，2 核、1 GB 内存、20 GB 硬盘，AlmaLinux 9

## 怎么用

**登录自己的 VPS，下载仓库后运行 `bash bench.sh`；只测下载就加 `download`。**

```bash
git clone https://github.com/bandwagonhost-reviews/bandwagonhost-benchmark.git
cd bandwagonhost-benchmark
bash bench.sh            # 全部，约 5 分钟
bash bench.sh download   # 只测下载，约 2 分钟
```

缺 sysbench、fio 时脚本会停下并提示安装命令：AlmaLinux、Rocky 先装 epel-release 再装 sysbench 和 fio；Debian、Ubuntu 直接 `apt install -y sysbench fio`。

## 测试机的结果

**CPU 单线程每秒 224.81 次、双线程 419.34 次；4K 随机读 182.0 MB/s、随机写 114.7 MB/s；ITDOG 国内三网平均 184～208 毫秒。**

<table>
<thead>
<tr><th width="269" align="left">文件</th><th width="681" align="left">内容</th></tr>
</thead>
<tbody>
<tr><td align="left"><code>results/day.txt</code></td><td align="left">白天跑一遍 <code>bench.sh</code> 的原样输出</td></tr>
<tr><td align="left"><code>results/night-download.txt</code></td><td align="left">晚上只跑下载的原样输出</td></tr>
<tr><td align="left"><code>results/midnight-download.txt</code></td><td align="left">洛杉矶半夜用 <code>bash bench.sh download</code> 只测下载的原样输出</td></tr>
<tr><td align="left"><code>results/itdog-isp.csv</code></td><td align="left">ITDOG 按运营商：检测点数、没回应的个数、平均、中位、最快、最慢</td></tr>
<tr><td align="left"><code>results/itdog-region.csv</code></td><td align="left">ITDOG 按地区：平均延迟、最快和最慢的检测点</td></tr>
<tr><td align="left"><code>results/hangzhou-ping.txt</code></td><td align="left">从杭州电信 ping 30 次，白天和晚高峰各一次</td></tr>
</tbody>
</table>

白天那次的硬盘部分：

```text
4K随机读： 182.0 MB/s， 46589 IOPS
4K随机写： 114.7 MB/s， 29357 IOPS
1M顺序读： 4688.2 MB/s， 4688 IOPS
1M顺序写： 2137.0 MB/s， 2137 IOPS
```

顺序读写这么高，多半是宿主机有缓存，看 4K 随机读写更能说明日常用起来的速度。

## 看结果时注意

**下载和延迟会随时段变，一次结果说明不了问题；同一项至少白天、晚上各测一次。**

<table>
<thead>
<tr><th width="188" align="left">现象</th><th width="874" align="left">原因</th></tr>
</thead>
<tbody>
<tr><td align="left">跨洲下载一次快一次慢</td><td align="left">单线程受对方服务器和时段影响大：同样从东京下，三个时段分别是每秒 1.9、16.8、5.5 MB</td></tr>
<tr><td align="left">新加坡下载两次都很慢</td><td align="left">那个测速文件所在的服务器本身慢，不代表这台 VPS</td></tr>
<tr><td align="left">顺序读写数字特别高</td><td align="left">宿主机缓存，参考 4K 随机读写</td></tr>
<tr><td align="left">不跑 Geekbench</td><td align="left">它会把结果和机器信息传到公开网站</td></tr>
<tr><td align="left">每项只跑 30 秒</td><td align="left">服务条款限制一小时平均 CPU：20G 套餐是一个核的 50%</td></tr>
</tbody>
</table>

## 在售套餐

> [!TIP]
> **拿不准就选线路优先的 40G CN2 GIA-E：CN2 GIA 线路，晚高峰也稳，多个机房能免费换。** 价格优先选 40G KVM PROMO（年付 $99.99）；配置优先选 80G KVM PROMO（4 GB 内存，月付 $19.99）。

<!-- 推荐套餐三张卡：由 businesses/bwg/github/cards.py 生成，改内容改 cards.json -->
<table>
<thead>
<tr><th width="400" align="center">价格优先</th><th width="400" align="center">⭐ 线路优先 · 推荐</th><th width="400" align="center">配置优先</th></tr>
</thead>
<tbody>
<tr><td align="center">40G KVM PROMO</td><td align="center"><b>40G CN2 GIA-E</b></td><td align="center">80G KVM PROMO</td></tr>
<tr><td align="center">$52.99&nbsp;/&nbsp;半年</td><td align="center"><b>$89.99&nbsp;/&nbsp;季</b></td><td align="center">$19.99&nbsp;/&nbsp;月</td></tr>
<tr><td align="center">2 GB 内存 · 40 GB 硬盘</td><td align="center"><b>2 GB 内存 · 40 GB 硬盘</b></td><td align="center">4 GB 内存 · 80 GB 硬盘</td></tr>
<tr><td align="center">普通线路 · 2 TB/月</td><td align="center"><b>CN2 GIA 线路 · 2000 GB/月</b></td><td align="center">普通线路 · 3 TB/月</td></tr>
<tr><td align="center">年付 $99.99，月均 8.3 美元</td><td align="center"><b>晚高峰也稳，可免费换机房</b></td><td align="center">月付 $19.99，不续即停</td></tr>
<tr><td align="center"><a href="https://www.bwg-cn88.com/24.html?f=gh-review-bench">查看购买页</a></td><td align="center"><b><a href="https://www.bwg-cn88.com/9.html?f=gh-review-bench">👉 查看购买页</a></b></td><td align="center"><a href="https://www.bwg-cn88.com/25.html?f=gh-review-bench">查看购买页</a></td></tr>
</tbody>
</table>

价格和库存以购买页为准。要更大的配置，看[全部在售方案](https://www.bwg-cn88.com/all.html?f=gh-review-bench)。

## 许可

脚本和数据按 [MIT](LICENSE) 许可发布，可以自由使用和修改。
