# Nhật ký công việc Tuần 2 (Weekly Worklog)

- **Môn học:** Điện toán Đám mây (Cloud Computing)
- **Đề tài:** Comparing NAT Instance and NAT Gateway on Cost, Performance, and Operations
- **Sinh viên thực hiện:** Lê Anh Duy — MSSV: `24110180`
- **Thời gian thực hiện:** 16/12/2026 – Rạng sáng 18/12/2026 (Tổng cộng: **8.5 giờ**)

| Ngày | Hạng mục công việc thực hiện | Kết quả / Minh chứng | Thời gian |
| :--- | :--- | :--- | :---: |
| 16/12/2026 | Rà soát góp ý Tuần 1, xem trước thông tin và cách làm từ AI; chốt kế hoạch triển khai NAT Instance trước và dời NAT Gateway sang Tuần 3 để tránh phí theo giờ trên AWS Learner Lab | Kế hoạch Tuần 2 & phương án cấu hình | 1 giờ |
| 17/12/2026 | Khởi tạo 2 Security Group `nat-sg` và `private-sg`, kiểm tra rule Inbound/Outbound | 2 ảnh chụp Security Group (`w2-01`, `w2-02`) | 1 giờ |
| 17/12/2026 – 18/12/2026 | Triển khai `nat-instance` và `private-ec2`, tắt Source/Dest Check và cấu hình `private-rt` trỏ `0.0.0.0/0` qua `nat-instance` | 3 ảnh chụp EC2 & Route Table (`w2-04` – `w2-06`) | 1.5 giờ |
| 18/12/2026 | Xử lý lỗi thiếu RAM (`OOM`) trên `t3.nano` bằng swap file `1G`, cài `iptables-services`, bật IP Forwarding & `MASQUERADE`; kiểm thử `ping` và `curl` từ `private-ec2` | 2 ảnh chụp cấu hình NAT & kết quả test (`w2-07`, `w2-08`) | 2 giờ |
| 18/12/2026 | Tổng hợp 7 ảnh minh chứng (commit `2e0c498`), đồng bộ cấu trúc thư mục repo, hoàn thiện báo cáo, worklog và nội dung nộp trên website môn học | Commit `2e0c498`, báo cáo Tuần 2 & worklog | 3 giờ |
| **Tổng** | | | **8.5 giờ** |

## Ghi chú

- **Điều chỉnh phạm vi so với kế hoạch ban đầu:** Riêng phần **NAT Gateway** được dời từ Tuần 2 sang đầu Tuần 3 để bật đúng lúc đo kiểm `iperf3`, tránh phát sinh phí theo giờ trên AWS Learner Lab khi chưa dùng tới.
- **Ghi chú thời gian thực hiện & lịch sử commit:** Em có xem trước thông tin và cách làm từ AI trước khi bắt tay làm, sau đó thực hiện toàn bộ cấu hình, xử lý lỗi, kiểm thử và hoàn thiện tài liệu liên tục trong một phiên xuyên đêm (**tối 17/12 rạng sáng 18/12/2026**) và không commit ngay ở từng bước trung gian. Vì vậy các commit trên repository nằm khá sát nhau vào cuối phiên; sang **Tuần 3**, em sẽ chia nhỏ và push dần ngay sau mỗi mốc công việc để dòng thời gian khớp với tiến độ thực tế.
- **Khai báo sử dụng AI:** Sử dụng Gemini để tham khảo thông tin và cách làm trước khi thực hiện, hướng dẫn thứ tự cấu hình AWS, chẩn đoán lỗi thiếu RAM (`OOM`) trên `t3.nano`, cung cấp lệnh `sysctl`/`iptables`/`ProxyCommand` và hỗ trợ soạn tài liệu Markdown. Toàn bộ hạ tầng, lệnh và kiểm thử đều do em trực tiếp chạy trên AWS Learner Lab (`us-east-1`)
