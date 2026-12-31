# Week 3: NAT Instance vs NAT Gateway Evaluation & Benchmarking

## 1. Thông tin chung
- **Sinh viên:** Lê Anh Duy
- **MSSV:** `24110180` (`24110180-create`)
- **Môi trường:** AWS Learner Lab
- 
## 2. Kiến trúc & Tài nguyên sử dụng

| Thành phần | Resource ID / Name | Chi tiết cấu hình |
| :--- | :--- | :--- |
| **VPC** | `vpc-040bbc1df59c1459e` (`nat-benchmark-vpc`) | CIDR `10.0.0.0/16` |
| **NAT Instance** | `i-0ff5ecbdac910c250` (`nat-instance`) | `t3.nano`, Public IP `13.220.91.232`, ENI `eni-038196de4df920871` |
| **Private EC2** | `i-0aa6c5d24e7ea4b6e` (`private-ec2`) | Private IP `10.0.139.190` (tạo tạm swap `512 MiB` để cài `iperf3`) |
| **Private Route Table** | `rtb-0c48d017dc23e6e16` (`private-rt`) | Route `0.0.0.0/0` chuyển đổi giữa `nat-instance` và `nat-gw-benchmark` khi đo |
| **NAT Gateway** | `nat-0eaa6437173d823e2` (`nat-gw-benchmark`) | Connectivity `Public`, Public IP `54.210.155.145`, Private IP `10.0.13.126`, Subnet `subnet-0253e480d79dbed5e` (`nat-benchmark-subnet-public1-us-east-1a`), ENI `eni-0cc39cd5e4fc4586b` |

- **Thời gian khởi tạo NAT Gateway:** `Friday, December 25, 2026 at 03:10:29 GMT+7`
- **Automation Script:** `setup-nat-instance.sh` (commit `1a5ed1f`)

## 3. Phương pháp đo kiểm (Benchmark Methodology)
Thực hiện SSH vào `private-ec2` (`10.0.139.190`) qua `nat-instance` (`13.220.91.232`), sau đó lần lượt trỏ route `0.0.0.0/0` của `private-rt` qua **NAT Instance** và **NAT Gateway** để chạy cùng bộ lệnh:

```bash
# Kiểm tra độ trễ và tỉ lệ mất gói
ping -c 20 8.8.8.8 && date

# Đo băng thông Upload (10 giây)
iperf3 -c iperf3.moji.fr -p 5204 -t 10 && date

# Đo băng thông Download - Reverse mode (10 giây)
iperf3 -c iperf3.moji.fr -p 5204 -t 10 -R && date
```

## 4. Kết quả so sánh (NAT Instance vs NAT Gateway)

| Tiêu chí | NAT Instance (`t3.nano`) | NAT Gateway (`nat-gw-benchmark`) |
| :--- | :--- | :--- |
| **Packet loss (`ping -c 20 8.8.8.8`)** | `0%` | `0%` |
| **RTT avg** | `1.263 ms` | `1.204 ms` |
| **Upload (`iperf3` sender / receiver)** | `294 Mbits/sec` | `355 Mbits/sec` / `352 Mbits/sec` (`423 MBytes`, `0` Retr) |
| **Download (`iperf3 -R` sender / receiver)** | `99.2 Mbits/sec` / `97.1 Mbits/sec` (`334` Retr) | `179 Mbits/sec` / `178 Mbits/sec` (`216 / 212 MBytes`, `0` Retr) |
| **Mốc thời gian đo `iperf3`** | `Thu Dec 24 19:49:32 UTC 2026` | `Thu Dec 24 20:22:31 – 20:22:45 UTC 2026` |

### Nhận xét kỹ thuật
- **Độ trễ (Latency):** Cả hai phương án đều đạt `0%` packet loss. **NAT Gateway** có RTT trung bình thấp hơn nhẹ (`1.204 ms` so với `1.263 ms`).
- **Băng thông (Throughput):** **NAT Gateway** cao hơn ở cả chiều Upload (`355 Mbits/sec` so với `294 Mbits/sec`) và đặc biệt ở chiều Download (`179 Mbits/sec` so với `99.2 Mbits/sec`).
- **Độ ổn định:** Khi đo Download qua `nat-instance` (`t3.nano`), ghi nhận `334` lần truyền lại gói tin (`Retr`), trong khi `nat-gw-benchmark` giữ `0` Retr ở cả hai chiều.

## 5. Dọn dẹp tài nguyên & Tối ưu chi phí (Cleanup)
Ngay sau khi hoàn tất đo kiểm và chụp bằng chứng, các tài nguyên tính phí đã được dọn dẹp:
1. Chuyển route `0.0.0.0/0` trên `private-rt` (`rtb-0c48d017dc23e6e16`) về lại `nat-instance` (`eni-038196de4df920871`, Status: `Active`).
2. Xóa NAT Gateway `nat-gw-benchmark` (`nat-0eaa6437173d823e2`).
3. Giải phóng Elastic IP `54.210.155.145` (xác nhận `Elastic IP addresses released.` lúc `3:34 AM 12/25/2026`).

## 6. Minh chứng (Evidence) 
- **Ảnh bằng chứng (`evidence/week-3/`):**
  - `05-nat-gateway-benchmark.png` — Kết quả `iperf3` Upload/Download qua NAT Gateway (`ip-10-0-139-190`).
  - `05a-nat-gateway-details.png` — Chi tiết cấu hình `nat-gw-benchmark` trên AWS Console (Account ID, Region, ARN, IP, trạng thái `Available`, mốc thời gian tạo).
  - `06-nat-gateway-cleanup.png` — Xác nhận giải phóng Elastic IP `54.210.155.145`.
