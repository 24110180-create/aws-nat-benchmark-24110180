# Báo cáo Tuần 2 — Triển khai & Kiểm thử NAT Instance (AWS NAT Benchmark)

- **Họ và tên:** Lê Anh Duy
- **MSSV:** `24110180`
- **Đề tài:** Comparing NAT Instance and NAT Gateway on Cost, Performance, and Operations
- **Môn học:** Điện toán đám mây (GVHD: Huỳnh Xuân Phụng)
- **Môi trường:** AWS Learner Lab (`us-east-1`), VPC `nat-benchmark-vpc` (`10.0.0.0/16`)
## 1. Tài nguyên đã triển khai

| Thành phần | Tên / ID | Thông số chính |
| :--- | :--- | :--- |
| Security Group (NAT) | `nat-sg` (`sg-0699d123f727f5dc1`) | Inbound: 2 rules; Outbound: `0.0.0.0/0` (All traffic) |
| Security Group (Private) | `private-sg` (`sg-07ee852ff0045ba96`) | Inbound: 1 rule; Outbound: `0.0.0.0/0` (All traffic) |
| NAT Instance | `nat-instance` (`i-0ff5ecbdac910c250`) | `t3.nano`, Amazon Linux 2023, Public IP `32.202.245.162`, Private IP `10.0.4.2`, Source/Dest Check: `disabled` |
| Private EC2 | `private-ec2` (`i-0aa6c5d24e7ea4b6e`) | `t3.nano`, Amazon Linux 2023, Private IP `10.0.139.190` |
| Route Table (Private) | `private-rt` | Route `0.0.0.0/0` trỏ tới `nat-instance` |

## 2. Cấu hình NAT trên `nat-instance`

1. **Xử lý sự cố thiếu RAM (`OOM`) trên `t3.nano`:** Khi chạy lệnh cài `iptables-services` gặp lỗi `Killed`. Em đã tạo swap file tạm `1G` (`/swapfile`) để hoàn tất cài đặt.
2. **Cài đặt `iptables-services`:** Phiên bản `iptables-services-1.8.8-3.amzn2023.0.2.noarch`.
3. **Bật IP Forwarding:**

   ```bash
   echo "net.ipv4.ip_forward = 1" | sudo tee /etc/sysctl.d/99-nat.conf
   sudo sysctl -p /etc/sysctl.d/99-nat.conf
   ```

4. **Cấu hình và lưu rule `MASQUERADE` trên card mạng `ens5`:**

   ```bash
   sudo iptables -t nat -A POSTROUTING -o ens5 -j MASQUERADE
   sudo service iptables save
   sudo systemctl enable --now iptables
   ```

## 3. Kết quả kiểm thử từ `private-ec2` (`10.0.139.190`)

SSH xuyên qua `nat-instance` (`32.202.245.162`) bằng `ProxyCommand`, sau đó kiểm thử kết nối ra Internet:

- **ICMP (`ping -c 4 8.8.8.8`):** `4 packets transmitted, 4 received, 0% packet loss`, `rtt min/avg/max/mdev = 1.203/1.245/1.302/0.035 ms`.
- **Kiểm tra Public IP (`curl -s https://checkip.amazonaws.com`):** Trả về **`32.202.245.162`**, khớp với Public IP của `nat-instance`.

## 4. Minh chứng & Commit đối chiếu

- **Commit upload ảnh minh chứng:** `2e0c498` (`Add Week 2 evidence screenshots`)
  https://github.com/24110180-create/aws-nat-benchmark-24110180/commit/2e0c498a0596ff3e44450ed154dd0f7130372061
- **Security Group `nat-sg`:** https://github.com/24110180-create/aws-nat-benchmark-24110180/blob/main/evidence/week-2/w2-01-nat-sg.png
- **Security Group `private-sg`:** https://github.com/24110180-create/aws-nat-benchmark-24110180/blob/main/evidence/week-2/w2-02-private-sg.png
- **Danh sách EC2 Instances:** https://github.com/24110180-create/aws-nat-benchmark-24110180/blob/main/evidence/week-2/w2-04-ec2-instances.png
- **Tắt Source/Dest Check trên `nat-instance`:** https://github.com/24110180-create/aws-nat-benchmark-24110180/blob/main/evidence/week-2/w2-05-source-dest-check.png
- **Route Table `private-rt` trỏ tới `nat-instance`:** https://github.com/24110180-create/aws-nat-benchmark-24110180/blob/main/evidence/week-2/w2-06-private-rt-nat.png
- **Cấu hình IP Forwarding & `iptables` MASQUERADE:** https://github.com/24110180-create/aws-nat-benchmark-24110180/blob/main/evidence/week-2/w2-07-iptables-nat.png
- **Kiểm thử `ping` và `curl` từ `private-ec2`:** https://github.com/24110180-create/aws-nat-benchmark-24110180/blob/main/evidence/week-2/w2-08-private-nat-test.png

## 5. Kế hoạch Tuần 3

- Tích hợp **NAT Gateway** *(dời từ kế hoạch Tuần 2 sang đầu Tuần 3 để bật đúng lúc đo kiểm, tránh phát sinh phí theo giờ trên AWS Learner Lab khi chưa dùng tới)*.
- Đo kiểm hiệu năng throughput bằng **`iperf3`** giữa mô hình NAT Instance và NAT Gateway.
- Thiết lập cơ chế **HA cho NAT Instance**, rà soát bảo mật và cấu hình giám sát bằng **CloudWatch**.
- Tự động hóa / IaC ở các phần phù hợp và đẩy commit dần theo từng mốc công việc.
