# Báo cáo Tuần 4 & Tổng kết Đề tài
**So sánh NAT Instance và NAT Gateway trên AWS về Chi phí, Hiệu năng và Vận hành**

| Thông tin | Chi tiết |
| :--- | :--- |
| **Sinh viên thực hiện** | Lê Anh Duy — MSSV: `24110180` (`24110180-create`) |
| **Môn học / GVHD** | Điện toán Đám mây (Cloud Computing) — Huỳnh Xuân Phụng |
| **Môi trường** | AWS Learner Lab (`6546-5439-3318`, Region `us-east-1`) |
| **Repository** | [aws-nat-benchmark-24110180](https://github.com/24110180-create/aws-nat-benchmark-24110180) |
| **Ngày hoàn thiện** | `01/01/2027` |

---

## 1. Tóm tắt kết quả (Executive Summary)

Đề tài đã triển khai thực tế hai mô hình kết nối Internet chiều ra (Outbound) cho máy chủ trong Private Subnet trên VPC `nat-benchmark-vpc` (`10.0.0.0/16`) và đánh giá trực tiếp trên ba tiêu chí:

- **Chi phí:** Nếu chạy liên tục 24/7 (`730 giờ/tháng`) tại `us-east-1`, `NAT Instance` (`t3.nano`) chỉ tốn **`$3.80/tháng`**, tiết kiệm hơn **`$29/tháng`** phí cố định so với `NAT Gateway` (`$32.85/tháng`, chưa tính `$0.045/GB` dữ liệu xử lý).
- **Hiệu năng:** Cả hai đạt `0%` packet loss khi `ping 8.8.8.8`. Tuy nhiên, `NAT Gateway` vượt trội về băng thông và độ ổn định với **`355 Mbps` Upload / `179 Mbps` Download (`0` Retr)**, so với **`294 Mbps` Upload / `99.2 Mbps` Download (`334` Retr)** trên `nat-instance` (`t3.nano`).
- **Vận hành & Dọn dẹp:** Đã tự động hóa cấu hình NAT Instance bằng `scripts/setup-nat-instance.sh`, giám sát CloudWatch kèm cảnh báo `StatusCheckFailed_System`, xóa `nat-gw-benchmark` sau khi đo và giải phóng toàn bộ Elastic IP bỏ trống (`54.210.155.145`, `34.192.173.69`, `44.193.178.65`).

---

## 2. Tiến trình thực hiện 4 tuần

| Tuần | Mục tiêu & Hạng mục hoàn thành | Tài liệu / Minh chứng | Thời gian |
| :---: | :--- | :--- | :---: |
| **1** | Quy hoạch CIDR `10.0.0.0/16` (4 Subnets trên 2 AZ), vẽ sơ đồ nền tảng, tạo VPC, IGW, S3 Bucket, gắn Tag (`Owner`, `Project`), kiểm tra `LabRole` | [`report-week1.pdf`](./report-week1.pdf), [`worklog-week1.md`](./worklog-week1.md), `evidence/week-1/` | `11.0 giờ` |
| **2** | Tạo `nat-sg` & `private-sg`; triển khai `nat-instance` (`t3.nano`) và `private-ec2`; tắt Source/Dest Check; xử lý OOM bằng swap `1G`; cấu hình `ip_forward` + `iptables MASQUERADE`; kiểm thử `ping`/`curl` | [`report-week2.md`](./report-week2.md), [`worklog-week2.md`](./worklog-week2.md), `evidence/week-2/` | `8.5 giờ` |
| **3** | Đẩy script `setup-nat-instance.sh`; tạo `nat-gw-benchmark`; đo đối chứng `ping`/`iperf3` giữa 2 mô hình; hoàn trả route và xóa NAT Gateway + EIP `54.210.155.145` | [`report-week3.md`](./report-week3.md), [`worklog-week3.md`](./worklog-week3.md), `evidence/week-3/` | `9.0 giờ` |
| **4** | Cập nhật sơ đồ kiến trúc tổng kết, giải phóng 2 EIP bỏ trống (`34.192.173.69`, `44.193.178.65`), kiểm tra giám sát CloudWatch trên `nat-instance` và hoàn thiện báo cáo tổng kết | [`report-week4.md`](./report-week4.md), [`worklog-week4.md`](./worklog-week4.md), `evidence/week-4/` | `... giờ` |

---

## 3. Kiến trúc hệ thống & Tự động hóa

- **Hạ tầng mạng:** VPC `nat-benchmark-vpc` (`vpc-040bbc1df59c1459e`, `10.0.0.0/16`), 2 Public Subnet (`10.0.1.0/24`, `10.0.2.0/24`), 2 Private Subnet trên 2 AZ (`us-east-1a`, `us-east-1b`), Internet Gateway `nat-benchmark-igw`, S3 Bucket `nat-benchmark-logs-24110180`.
- **Máy chủ & Bảo mật:**
  - `nat-instance` (`i-0ff5ecbdac910c250`, `t3.nano`, Amazon Linux 2023, ENI `eni-038196de4df920871`, Source/Dest Check: `disabled`, SG `nat-sg` / `sg-0699d123f727f5dc1`).
  - `private-ec2` (`i-0aa6c5d24e7ea4b6e`, `t3.nano`, Private IP `10.0.139.190`, SG `private-sg` / `sg-07ee852ff0045ba96`).
- **Định tuyến & Đối chứng:** `private-rt` (`rtb-0c48d017dc23e6e16`) trỏ `0.0.0.0/0` qua `nat-instance`; trong Tuần 3 tạm chuyển sang `nat-gw-benchmark` (`nat-0eaa6437173d823e2`, EIP `54.210.155.145`) để đo rồi hoàn trả lại.
- **Tự động hóa:** [`scripts/setup-nat-instance.sh`](../scripts/setup-nat-instance.sh) (commit `1a5ed1f`) tự động tạo swap `1G` tránh lỗi OOM trên `t3.nano`, bật `net.ipv4.ip_forward = 1`, cài `iptables-services`, thêm rule `MASQUERADE` và lưu cấu hình.
- **Sơ đồ kiến trúc:**
  - Bản tổng kết toàn bài: [`architecture/architecture-diagram-end.png`](../architecture/architecture-diagram-end.png) | [`.drawio`](../architecture/architecture-diagram-end.drawio)
  - Bản nền tảng Tuần 1: [`architecture/architecture-diagram.png`](../architecture/architecture-diagram.png)

---

## 4. Kết quả đo kiểm hiệu năng

### 4.1 Kiểm thử kết nối cơ bản (Tuần 2)
Từ `private-ec2` (`10.0.139.190`) qua `nat-instance`:
- `ping -c 4 8.8.8.8`: `0%` packet loss, `rtt min/avg/max/mdev = 1.203/1.245/1.302/0.035 ms`.
- `curl -s https://checkip.amazonaws.com`: trả về `32.202.245.162` (khớp Public IP của `nat-instance` thời điểm đo).

### 4.2 Benchmark đối chứng `ping` & `iperf3` (Tuần 3)
Đo từ `private-ec2` (`10.0.139.190`) tới `iperf3.moji.fr:5204` (`-t 10`):

| Tiêu chí | NAT Instance (`t3.nano`) | NAT Gateway (`nat-gw-benchmark`) | Chênh lệch / Đánh giá |
| :--- | :---: | :---: | :--- |
| **Packet loss (`ping -c 20 8.8.8.8`)** | `0%` | `0%` | Tương đương |
| **RTT trung bình** | `1.263 ms` | `1.204 ms` | NAT Gateway thấp hơn `0.059 ms` |
| **Upload (`iperf3`)** | `294 Mbits/sec` | `355 / 352 Mbits/sec` (`0` Retr) | NAT Gateway cao hơn `+20.7%` |
| **Download (`iperf3 -R`)** | `99.2 / 97.1 Mbits/sec` (`334` Retr) | `179 / 178 Mbits/sec` (`0` Retr) | NAT Gateway cao hơn `+80.4%`, không rớt/lặp gói |

*(Mốc đo: NAT Instance `Thu Dec 24 19:49:32 UTC 2026`; NAT Gateway `Thu Dec 24 20:22:31 – 20:22:45 UTC 2026`.)*

---

## 5. So sánh chi phí (`us-east-1`, 730 giờ/tháng)

| Thành phần | Chi phí cố định / tháng | Phí dữ liệu xử lý | Ghi chú |
| :--- | :---: | :---: | :--- |
| **NAT Instance (`t3.nano`)** | **`$3.80 / tháng`** | Không tính riêng | Tự quản lý OS, `iptables`, swap và giới hạn CPU credit |
| **NAT Gateway (`nat-gw-benchmark`)** | **`$32.85 / tháng`** | **`$0.045 / GB`** | Dịch vụ managed của AWS; đã xóa sau đo kiểm |
| **Elastic IP (EIP) không gắn** | **`$3.65 / tháng / IP`** | — | Đã giải phóng toàn bộ EIP bỏ trống |

> **Nhận xét:** Với môi trường học tập, dev/test hoặc lưu lượng thấp, `nat-instance` tiết kiệm đáng kể chi phí cố định (hơn `$29/tháng`). Khi hệ thống chạy production với lưu lượng lớn, cần cân nhắc thêm công sức vận hành và rủi ro downtime để so sánh tổng chi phí sở hữu (TCO).

---

## 6. Vận hành, Giám sát (CloudWatch), HA & Dọn dẹp

- **Giám sát CloudWatch:** Theo dõi các metric `NetworkIn`, `NetworkOut`, `CPUCreditBalance` trên `nat-instance` và duy trì **1 Alarm `StatusCheckFailed_System`** nhằm phát hiện sớm lỗi hệ thống.
  - Minh chứng: [`evidence/week-4/02-cloudwatch-nat-instance.png`](../evidence/week-4/02-cloudwatch-nat-instance.png)
- **Đánh giá High Availability (HA):** Một `nat-instance` đặt đơn lẻ tại `us-east-1a` là điểm lỗi đơn (Single Point of Failure). Trong thực tế, cần triển khai NAT trên nhiều AZ hoặc chuyển sang NAT Gateway.
- **Dọn dẹp tài nguyên:**
  - `25/12/2026` (Tuần 3): Hoàn trả route về `nat-instance`, xóa `nat-gw-benchmark` và giải phóng EIP `54.210.155.145` ([`06-nat-gateway-cleanup.png`](../evidence/week-3/06-nat-gateway-cleanup.png)).
  - `01/01/2027` (Tuần 4): Giải phóng 2 EIP bỏ trống `34.192.173.69` và `44.193.178.65` ([`01-eip-cleanup-week4.png`](../evidence/week-4/01-eip-cleanup-week4.png)).

---

## 7. Kết luận & Khuyến nghị

1. **Chọn `NAT Instance` (`t3.nano`)** cho môi trường lab, dev/test, lưu lượng thấp khi ưu tiên tiết kiệm chi phí và chấp nhận tự quản lý OS/routing.
2. **Chọn `NAT Gateway`** cho môi trường production cần băng thông ổn định (`0` Retr), tính sẵn sàng cao và ít tốn công vận hành.
3. **Kinh nghiệm thực hành:** Luôn thiết lập swap tạm trên instance RAM nhỏ (`t3.nano`), kiểm tra lại toàn bộ tài nguyên tính phí (đặc biệt là NAT Gateway và Elastic IP không gắn) ngay sau mỗi phiên lab.

---

## 8. Video demo & Khai báo sử dụng AI

- **Video demo tổng kết (≤ 10 phút):** `[https://youtu.be/SDYatKsEJko?si=M_qAyd5xNuw6b20X]`
- **Khai báo sử dụng AI:** Trong quá trình thực hiện đề tài, em có sử dụng Gemini để tham khảo kiến thức NAT Instance/NAT Gateway, chẩn đoán lỗi `OOM` trên `t3.nano`, hỗ trợ viết script `setup-nat-instance.sh`, dựng mã XML sơ đồ kiến trúc tổng kết và định dạng các báo cáo/worklog Markdown. Toàn bộ tài nguyên AWS, thao tác cấu hình, đo kiểm hiệu năng, dọn dẹp EIP và chụp minh chứng đều do em trực tiếp thực hiện trên AWS Learner Lab (`us-east-1`).
