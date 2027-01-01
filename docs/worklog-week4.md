# Nhật ký công việc Tuần 4 (Weekly Worklog)

- **Môn học:** Điện toán Đám mây (Cloud Computing)
- **Đề tài:** Comparing NAT Instance and NAT Gateway on Cost, Performance, and Operations
- **Sinh viên thực hiện:** Lê Anh Duy — MSSV: `24110180`
- **Thời gian thực hiện:** 31/12/2026 – 01/01/2027 (Tổng cộng: **9.0 giờ**)

| Ngày | Hạng mục công việc thực hiện | Kết quả / Minh chứng | Thời gian |
| :--- | :--- | :--- | :---: |
| 31/12/2026 | Rà soát lại toàn bộ hạ tầng trên AWS Learner Lab (`us-east-1`), giải phóng 2 Elastic IP bỏ trống (`34.192.173.69` và `44.193.178.65`) và kiểm tra lại trạng thái `NAT Gateway` đã xóa | `No Elastic IP addresses found in this Region`; ảnh `evidence/week-4/01-eip-cleanup-week4.png` | 1.5 giờ |
| 31/12/2026 | Kiểm tra CloudWatch Metrics (`NetworkIn`, `NetworkOut`, `CPUCreditBalance`) và lịch sử cảnh báo `nat-instance-ha-recovery` (`StatusCheckFailed_System`) | Ghi nhận đỉnh `671.9k Bytes` ngày `31/12/2026`, cảnh báo hoạt động bình thường; ảnh `evidence/week-4/02-cloudwatch-nat-instance.png` | 2.0 giờ |
| 01/01/2027 | Hoàn thiện sơ đồ kiến trúc tổng kết, đồng bộ bảng so sánh hiệu năng/chi phí, sửa lỗi hiển thị link YouTube và rà soát `README.md`, `docs/report-week4.md` | `architecture/architecture-diagram-end.png`, `architecture/architecture-diagram-end.drawio`, `README.md`, `docs/report-week4.md` | 2.5 giờ |
| 01/01/2027 | Soạn kịch bản demo, quay video demo trực tiếp trên AWS Console & CloudWatch, đăng tải lên YouTube và gắn link vào báo cáo | Video demo: [YouTube](https://youtu.be/SDYatKsEJko?si=M_qAyd5xNuw6b20X) | 2.0 giờ |
| 01/01/2027 | Hoàn thiện nhật ký công việc `docs/worklog-week4.md`, kiểm tra cấu trúc thư mục repository và chuẩn bị nộp bài tổng kết | File `docs/worklog-week4.md` & repo hoàn chỉnh | 1.0 giờ |
| **Tổng** | | | **9.0 giờ** |

## Ghi chú

- **Tối ưu chi phí & dọn dẹp tài nguyên:** Toàn bộ `NAT Gateway` (`nat-gw-benchmark` đã xóa ở Tuần 3) và 2 Elastic IP bỏ trống (`34.192.173.69`, `44.193.178.65`) đều đã được giải phóng, đảm bảo không còn tài nguyên dư thừa phát sinh phí tại `us-east-1`.
- **Giám sát CloudWatch & HA:** Cảnh báo `nat-instance-ha-recovery` (`StatusCheckFailed_System >= 1 for 1 datapoints within 1 minute`) ghi nhận không có lần báo lỗi (`ALARM`), chỉ chuyển đổi giữa `Insufficient data` (khi tắt lab) và `OK` (khi bật lab ngày `24/12/2026`, `31/12/2026` và `01/01/2027`).
- **Khai báo sử dụng AI:** Sử dụng Gemini để hỗ trợ xây dựng, sửa lỗi định dạng liên kết Markdown và trình bày file `docs/worklog-week4.md`. Toàn bộ thao tác trên AWS Learner Lab, giải phóng Elastic IP, kiểm tra CloudWatch, quay video demo, đăng tải YouTube và cập nhật repository đều do em trực tiếp thực hiện.
