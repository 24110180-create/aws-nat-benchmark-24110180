# Báo cáo Tuần 3 — Tích hợp NAT Gateway, Đo kiểm & Dọn dẹp tài nguyên (AWS NAT Benchmark)

- **Họ và tên:** Lê Anh Duy
- **MSSV:** `24110180`
- **Đề tài:** Comparing NAT Instance and NAT Gateway on Cost, Performance, and Operations
- **Môn học:** Điện toán đám mây (GVHD: Huỳnh Xuân Phụng)
- **Môi trường:** AWS Learner Lab (`6546-5439-3318`, `us-east-1`), VPC `nat-benchmark-vpc` (`10.0.0.0/16`)
- **Repository:** [aws-nat-benchmark-24110180](https://github.com/24110180-create/aws-nat-benchmark-24110180) ([`README.md`](https://github.com/24110180-create/aws-nat-benchmark-24110180/blob/main/README.md))

## 1. Tài nguyên đã triển khai và sử dụng

| Thành phần | Tên / ID | Thông số chính |
| :--- | :--- | :--- |
| NAT Instance | `nat-instance` (`i-0ff5ecbdac910c250`) | `t3.nano`, Public IP `13.220.91.232`, ENI `eni-038196de4df920871` |
| Private EC2 | `private-ec2` (`i-0aa6c5d24e7ea4b6e`) | Private IP `10.0.139.190` (tạo tạm swap `512 MiB` để cài `iperf3`) |
| Route Table (Private) | `private-rt` (`rtb-0c48d017dc23e6e16`) | Route `0.0.0.0/0` chuyển đổi giữa `nat-instance` và `nat-gw-benchmark` khi đo |
| NAT Gateway | `nat-gw-benchmark` (`nat-0eaa6437173d823e2`) | Connectivity `Public`, Public IP `54.210.155.145`, Private IP `10.0.13.126`, Subnet `nat-benchmark-subnet-public1-us-east-1a`, ENI `eni-0cc39cd5e4fc4586b`, Created `25/12/2026 03:10:29 GMT+7` |

## 2. Tự động hóa, Cấu hình đo kiểm & Dọn dẹp tài nguyên

1. **Tự động hóa cấu hình NAT Instance:** Bổ sung script `setup-nat-instance.sh` lên repository (commit [`1a5ed1f`](https://github.com/24110180-create/aws-nat-benchmark-24110180/commit/1a5ed1f), trạng thái `Verified`).
2. **Triển khai NAT Gateway (`nat-gw-benchmark`):** Khởi tạo NAT Gateway ở chế độ `Public` tại subnet `nat-benchmark-subnet-public1-us-east-1a`, gắn Elastic IP `54.210.155.145` và trỏ tạm route `0.0.0.0/0` của `private-rt` qua NAT Gateway để đo kiểm. Xem ảnh chi tiết tại [`05a-nat-gateway-details.png`](https://github.com/24110180-create/aws-nat-benchmark-24110180/blob/main/evidence/week-3/05a-nat-gateway-details.png).
3. **Chuẩn bị công cụ đo trên `private-ec2` (`10.0.139.190`):** Tạo swap file tạm `512 MiB` để cài đặt `iperf3`, thực hiện đo cùng bộ lệnh cho cả NAT Instance và NAT Gateway:
   ```bash
   ping -c 20 8.8.8.8 && date
   iperf3 -c iperf3.moji.fr -p 5204 -t 10 && date
   iperf3 -c iperf3.moji.fr -p 5204 -t 10 -R && date
   ```
4. **Dọn dẹp tài nguyên sau đo kiểm (tối ưu credit AWS Learner Lab):**
   - Hoàn trả route `0.0.0.0/0` của `private-rt` (`rtb-0c48d017dc23e6e16`) về `nat-instance` (`eni-038196de4df920871`, Status `Active`).
   - Xóa NAT Gateway `nat-gw-benchmark` (`nat-0eaa6437173d823e2`).
   - Giải phóng Elastic IP `54.210.155.145` (xác nhận `Elastic IP addresses released.` lúc `3:34 AM 12/25/2026`). Xem minh chứng tại [`06-eip-cleanup.png`](https://github.com/24110180-create/aws-nat-benchmark-24110180/blob/main/evidence/week-3/06-eip-cleanup.png).

## 3. Kết quả đo kiểm từ `private-ec2` (`10.0.139.190`)

| Tiêu chí | NAT Instance (`t3.nano`) | NAT Gateway (`nat-gw-benchmark`) |
| :--- | :--- | :--- |
| Packet loss (`ping -c 20 8.8.8.8`) | `0%` | `0%` |
| RTT avg | `1.263 ms` | `1.204 ms` |
| Upload (`iperf3` sender / receiver) | `294 Mbits/sec` | `355 Mbits/sec` / `352 Mbits/sec` (`423 MBytes`, `0` Retr) |
| Download (`iperf3 -R` sender / receiver) | `99.2 Mbits/sec` / `97.1 Mbits/sec` (`334` Retr) | `179 Mbits/sec` / `178 Mbits/sec` (`216 / 212 MBytes`, `0` Retr) |
| Mốc thời gian đo `iperf3` | `Thu Dec 24 19:49:32 UTC 2026` | `Thu Dec 24 20:22:31 – 20:22:45 UTC 2026` |

*(Xem kết quả đo trực tiếp qua NAT Gateway tại [`05-nat-gateway-benchmark.png`](https://github.com/24110180-create/aws-nat-benchmark-24110180/blob/main/evidence/week-3/05-nat-gateway-benchmark.png).)*

**Nhận xét nhanh:**
- **Độ trễ:** Cả hai phương án đều đạt `0%` packet loss; NAT Gateway có RTT trung bình thấp hơn nhẹ (`1.204 ms` so với `1.263 ms`).
- **Băng thông & độ ổn định:** NAT Gateway đạt tốc độ cao hơn ở cả chiều Upload (`355 Mbits/sec` so với `294 Mbits/sec`) và Download (`179 Mbits/sec` so với `99.2 Mbits/sec`), đồng thời duy trì `0` Retr trong khi `nat-instance` ghi nhận `334` lần truyền lại gói tin ở chiều Download.

## 4. Minh chứng & Commit đối chiếu

### Lịch sử Commit (nhánh `main`, `25/12/2026`, trạng thái `Verified`)
- [`539e9cf`](https://github.com/24110180-create/aws-nat-benchmark-24110180/commit/539e9cf) — `Add files via upload` (bản upload minh chứng mới nhất)
- [`9865b7d`](https://github.com/24110180-create/aws-nat-benchmark-24110180/commit/9865b7d) — `Add files via upload`
- [`bb377b0`](https://github.com/24110180-create/aws-nat-benchmark-24110180/commit/bb377b0) — `Create README.md`
- [`1a5ed1f`](https://github.com/24110180-create/aws-nat-benchmark-24110180/commit/1a5ed1f) — `Add setup-nat-instance.sh automation script`

### Ảnh minh chứng (`evidence/week-3/`)
- **Kết quả `iperf3` Upload/Download qua NAT Gateway:** [`05-nat-gateway-benchmark.png`](https://github.com/24110180-create/aws-nat-benchmark-24110180/blob/main/evidence/week-3/05-nat-gateway-benchmark.png)
- **Chi tiết cấu hình `nat-gw-benchmark` trên AWS Console:** [`05a-nat-gateway-details.png`](https://github.com/24110180-create/aws-nat-benchmark-24110180/blob/main/evidence/week-3/05a-nat-gateway-details.png)
- **Xác nhận giải phóng Elastic IP `54.210.155.145`:** [`06-nat-gateway-cleanup.png`](https://github.com/24110180-create/aws-nat-benchmark-24110180/blob/main/evidence/week-3/06-eip-cleanup.png)

## 5. Kế hoạch Tuần 4

- So sánh chi phí vận hành thực tế theo mô hình tính phí của AWS (EC2 `t3.nano` so với phí theo giờ + phí xử lý dữ liệu của NAT Gateway).
- Bổ sung kiểm tra giải phóng các Elastic IP bỏ trống còn lại (`34.192.173.69`, `44.193.178.65`) nếu không còn sử dụng.
- Hoàn thiện phần phân tích HA, bảo mật và giám sát (CloudWatch) cho báo cáo tổng kết.
- Cập nhật và chuẩn hóa toàn bộ `README.md` cùng bộ ảnh minh chứng trên GitHub trước khi nộp bài.
