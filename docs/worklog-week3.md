# Nhật ký công việc Tuần 3 (Weekly Worklog)

- **Môn học:** Điện toán Đám mây (Cloud Computing)
- **Đề tài:** Comparing NAT Instance and NAT Gateway on Cost, Performance, and Operations
- **Sinh viên thực hiện:** Lê Anh Duy — MSSV: `24110180`
- **Thời gian thực hiện:** (Tổng cộng: **9.0 giờ**)

| Ngày | Hạng mục công việc thực hiện | Kết quả / Minh chứng | Thời gian |
| :--- | :--- | :--- | :---: |
| 24/12/2026 | Xem trước thông tin các phần Tuần 3, tham khảo tài liệu và hướng dẫn từ AI về NAT Gateway, cách dùng `iperf3`, viết script tự động hóa và phương án tối ưu chi phí trên AWS Learner Lab | Chốt kịch bản đo kiểm, danh sách lệnh và kế hoạch bật/xóa NAT Gateway đúng lúc đo | 1.5 giờ |
| 25/12/2026 | Viết và đẩy script tự động hóa cấu hình NAT Instance (`setup-nat-instance.sh`) lên repository | Script `setup-nat-instance.sh` (commit `1a5ed1f`, trạng thái `Verified`) | 1.0 giờ |
| 25/12/2026 | Chuẩn bị công cụ đo (`swap` tạm `512 MiB`, cài `iperf3`) trên `private-ec2` (`10.0.139.190`); đo `ping` và `iperf3` (Upload/Download) qua `nat-instance` (`t3.nano`) | `ping` `0%` loss (`avg 1.263 ms`), Upload `294 Mbits/sec`, Download `99.2 Mbits/sec` (`334` Retr) | 2.0 giờ |
| 25/12/2026 | Khởi tạo NAT Gateway `nat-gw-benchmark` (`nat-0eaa6437173d823e2`, Public IP `54.210.155.145`), chuyển route `0.0.0.0/0` trên `private-rt` và chạy bộ lệnh đo `ping`/`iperf3` | `ping` `0%` loss (`avg 1.204 ms`), Upload `355 Mbits/sec`, Download `179 Mbits/sec` (`0` Retr); ảnh `05-nat-gateway-benchmark.png`, `05a-nat-gateway-details.png` | 2.0 giờ |
| 25/12/2026 | Dọn dẹp tài nguyên phát sinh phí: trả route `0.0.0.0/0` về `nat-instance` (`eni-038196de4df920871`), xóa `nat-gw-benchmark` và giải phóng Elastic IP `54.210.155.145` | Xác nhận `Elastic IP addresses released.` lúc `3:34 AM 12/25/2026`; ảnh `06-nat-gateway-cleanup.png` | 1.0 giờ |
| 25/12/2026 | Tải toàn bộ ảnh minh chứng lên repo, soạn và chuẩn hóa `README.md`, báo cáo Tuần 3 và worklog Tuần 3 | Commit `539e9cf`, `9865b7d`, `bb377b0` (nhánh `main`, `Verified`), `report-week3.md` & `worklog-week3.md` | 1.5 giờ |
| **Tổng** | | | **9.0 giờ** |

## Ghi chú

- **Tối ưu chi phí trên AWS Learner Lab:** NAT Gateway `nat-gw-benchmark` (`nat-0eaa6437173d823e2`) chỉ được khởi tạo đúng lúc đo kiểm (`03:10:29 GMT+7`) và đã xóa cùng với giải phóng Elastic IP `54.210.155.145` ngay sau khi hoàn tất (`03:34 GMT+7`) để tránh bị trừ credit theo giờ.
- **Ghi chú thời gian thực hiện & lịch sử commit:** Em có xem trước thông tin và cách làm trước khi bắt tay thực hiện; sau đó toàn bộ thao tác cấu hình, đo kiểm, dọn dẹp và upload tài liệu/minh chứng được đồng bộ lên nhánh `main` ngày `25/12/2026` 
- **Khai báo sử dụng AI:** Sử dụng Gemini để tham khảo trước thông tin các phần, hướng dẫn thứ tự kiểm tra và chụp ảnh minh chứng (`nat-gw-benchmark`, giải phóng Elastic IP), tổng hợp số liệu `ping`/`iperf3`, rà soát và định dạng báo cáo Tuần 3 cùng file worklog.
