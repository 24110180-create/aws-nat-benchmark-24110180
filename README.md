# Comparing NAT Instance and NAT Gateway on Cost, Performance, and Operations

Đồ án môn **Điện toán Đám mây (Cloud Computing)** — triển khai và so sánh thực tế hai giải pháp kết nối Internet chiều ra (Outbound) cho máy chủ trong Private Subnet trên AWS là **NAT Instance** và **NAT Gateway**.

| Thông tin | Chi tiết |
| :--- | :--- |
| **Sinh viên thực hiện** | Lê Anh Duy — MSSV: `24110180` (`24110180-create`) |
| **Giảng viên hướng dẫn** | Huỳnh Xuân Phụng |
| **Môi trường** | AWS Learner Lab (`6546-5439-3318`, Region `us-east-1`) |
| **Ngày cập nhật** | `01/01/2027` |
| **Video demo tổng kết** | https://youtu.be/SDYatKsEJko?si=M_qAyd5xNuw6b20X |

---

## 1. Sơ đồ kiến trúc tổng kết


- **Bản tổng kết toàn bài:** [`architecture/architecture-diagram-end.png`](architecture/architecture-diagram-end.png) | [`.drawio`](architecture/architecture-diagram-end.drawio) — gồm VPC `nat-benchmark-vpc` (`10.0.0.0/16`), 4 Subnets trên 2 AZ (`us-east-1a`, `us-east-1b`), `Internet Gateway`, `nat-instance` (`t3.nano`), `NAT Gateway` nét đứt *(đã xóa sau Tuần 3)*, `private-ec2` (`10.0.139.190`), `S3 Bucket` và `CloudWatch`.

---

## 2. Tóm tắt kết quả so sánh

Đo kiểm trực tiếp từ `private-ec2` (`10.0.139.190`) trong VPC `nat-benchmark-vpc` (`10.0.0.0/16`) tới `8.8.8.8` và `iperf3.moji.fr:5204` (`-t 10`):

| Tiêu chí | NAT Instance (`t3.nano`) | NAT Gateway (`nat-gw-benchmark`) |
| :--- | :---: | :---: |
| **Chi phí cố định (`us-east-1`, 730 giờ/tháng)** | **`$3.80 / tháng`** | **`$32.85 / tháng`** *(+ `$0.045 / GB`)* |
| **Packet loss (`ping -c 20 8.8.8.8`)** | `0%` | `0%` |
| **RTT trung bình** | `1.263 ms` | `1.204 ms` |
| **Upload (`iperf3`)** | `294 Mbits/sec` | `355 / 352 Mbits/sec` (`0` Retr) |
| **Download (`iperf3 -R`)** | `99.2 / 97.1 Mbits/sec` (`334` Retr) | `179 / 178 Mbits/sec` (`0` Retr) |
| **Vận hành & HA** | Tự quản lý OS, `iptables`, swap; SPOF trên 1 AZ | Dịch vụ managed của AWS; độ ổn định cao |

- **Kết luận:** `nat-instance` (`t3.nano`) phù hợp cho môi trường lab, dev/test hoặc lưu lượng thấp nhờ tiết kiệm hơn `$29/tháng` phí cố định. `NAT Gateway` phù hợp cho production khi cần băng thông cao, `0` Retr và giảm công vận hành.
- **Giám sát & Dọn dẹp:** Đã cấu hình CloudWatch theo dõi `NetworkIn`, `NetworkOut`, `CPUCreditBalance` kèm **1 Alarm `StatusCheckFailed_System`**; xóa `nat-gw-benchmark` (`25/12/2026`) và giải phóng toàn bộ Elastic IP bỏ trống (`54.210.155.145`, `34.192.173.69`, `44.193.178.65`).

---

## 3. Tiến độ & Tài liệu 4 tuần

| Tuần | Nội dung chính | Báo cáo | Worklog | Minh chứng |
| :---: | :--- | :---: | :---: | :---: |
| **Tuần 1** | Quy hoạch CIDR, thiết kế sơ đồ, dựng VPC, 4 Subnets, IGW, S3 Bucket | [`report-week1.pdf`](docs/report-week1.pdf) | [`worklog-week1.md`](docs/worklog-week1.md) | [`evidence/week-1/`](evidence/week-1/) |
| **Tuần 2** | Triển khai `nat-instance` & `private-ec2`, xử lý OOM bằng swap `1G`, cấu hình `iptables MASQUERADE` | [`report-week2.md`](docs/report-week2.md) | [`worklog-week2.md`](docs/worklog-week2.md) | [`evidence/week-2/`](evidence/week-2/) |
| **Tuần 3** | Script tự động hóa, tích hợp `nat-gw-benchmark`, đo `ping`/`iperf3` & xóa NAT GW | [`report-week3.md`](docs/report-week3.md) | [`worklog-week3.md`](docs/worklog-week3.md) | [`evidence/week-3/`](evidence/week-3/) |
| **Tuần 4** | Cập nhật sơ đồ tổng kết, dọn 2 EIP bỏ trống, CloudWatch & báo cáo toàn bài | [`report-week4.md`](docs/report-week4.md) | [`worklog-week4.md`](docs/worklog-week4.md) | [`evidence/week-4/`](evidence/week-4/) |

---

## 4. Cấu trúc repository

```text
aws-nat-benchmark-24110180/
├── architecture/                         # Sơ đồ kiến trúc Sơ bộ & Tổng kết
│   ├── architecture-diagram.drawio      
│   ├── architecture-diagram.png         
│   ├── architecture-diagram-end.drawio   
│   └── architecture-diagram-end.png     
├── docs/                                 # Báo cáo và Worklog từ Tuần 1 đến Tuần 4
│   ├── report-week1.pdf
│   ├── worklog-week1.md
│   ├── report-week2.md
│   ├── worklog-week2.md
│   ├── report-week3.md
│   ├── worklog-week3.md
│   ├── report-week4.md                   # Báo cáo tổng kết toàn bài & Tuần 4
│   └── worklog-week4.md
├── evidence/                             # Ảnh chụp minh chứng AWS Console, đo kiểm, dọn dẹp
│   ├── week-1/
│   ├── week-2/
│   ├── week-3/
│   └── week-4/
├── scripts/
│   └── setup-nat-instance.sh             # Script tự động tạo swap 1G, bật IP Forwarding & MASQUERADE
└── README.md
```

---

## 5. Khai báo sử dụng AI

Trong quá trình thực hiện đề tài, sinh viên có sử dụng công cụ AI (Gemini) để hỗ trợ tham khảo lý thuyết NAT Instance/NAT Gateway, chẩn đoán lỗi `OOM` trên `t3.nano`, hỗ trợ viết script `setup-nat-instance.sh`, dựng mã XML sơ đồ kiến trúc tổng kết và định dạng tài liệu Markdown. Toàn bộ tài nguyên AWS, thao tác cấu hình, đo kiểm hiệu năng, dọn dẹp Elastic IP và chụp minh chứng đều do sinh viên trực tiếp thực hiện và kiểm tra trên AWS Learner Lab (`us-east-1`).
