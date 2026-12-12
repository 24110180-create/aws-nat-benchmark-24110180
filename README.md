# Comparing NAT Instance and NAT Gateway on Cost, Performance, and Operations
- **Môn học:** Điện toán Đám mây (Cloud Computing)
- **Sinh viên thực hiện:** Lê Anh Duy — **MSSV:** `24110180`
- **Môi trường:** AWS Learner Lab (`us-east-1`)

## 1. Giới thiệu & Mục tiêu dự án
Dự án tìm hiểu và thực hành so sánh hai giải pháp kết nối Internet chiều ra (Outbound) cho các máy chủ nằm trong mạng nội bộ (Private Subnet) trên AWS là **NAT Gateway** và **NAT Instance**. Các tiêu chí dự kiến khảo sát trong suốt học kỳ gồm:
- **Chi phí:** Ước tính chi phí duy trì theo giờ và lưu lượng sử dụng.
- **Hiệu năng:** Đo thử tốc độ mạng (băng thông, độ trễ) giữa hai giải pháp.
- **Vận hành:** Đánh giá mức độ thuận tiện khi cấu hình, giám sát và dự phòng hệ thống.

## 2. Kế hoạch thực hiện trong 4 tuần (Tối thiểu 8 giờ/tuần)
- **Tuần 1 (03/12 – 12/12/2026) — Đã hoàn thành (10.0 giờ):** Tìm hiểu các dịch vụ, thiết kế kiến trúc, vẽ sơ đồ, thiết lập nền tảng (VPC, 4 Subnets, IGW, IAM `LabRole`, S3 Bucket) và áp dụng Tags (`Owner`, `Project`).
- **Tuần 2 — Kế hoạch:** Triển khai các tính năng cốt lõi trên AWS (cấu hình định tuyến, triển khai NAT Instance / NAT Gateway) và kiểm thử từng thành phần.
- **Tuần 3 — Kế hoạch:** Tích hợp, bảo mật, giám sát (CloudWatch), đo kiểm hiệu năng và tự động hóa bằng IaC nếu phù hợp.
- **Tuần 4 — Kế hoạch:** Kiểm thử tổng thể, tối ưu chi phí, dọn dẹp tài nguyên và viết báo cáo, chuẩn bị demo.

## 3. Cấu trúc thư mục
- `architecture/`: Sơ đồ kiến trúc mạng tổng quan (`.drawio` và `.png`).
- `docs/`: Báo cáo tiến độ Tuần 1 (`HinhAnhMinhChung_Tuan1.pdf`) và nhật ký công việc 10 giờ (`worklog-week1.md`).
- `evidence/week-1/`: Ảnh chụp màn hình kiểm tra các tài nguyên AWS đã tạo ở Tuần 1.
