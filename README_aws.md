# Hướng dẫn Thực hành LAB 16: Cloud AI Environment Setup — AWS (CPU / Free Tier)

Trong bài này bạn dùng **Terraform** tạo **một EC2 `t3.micro`** trong **Default VPC** (không GPU, không NAT, không ALB). Trên máy chạy API ML nhỏ (**Iris + Logistic Regression**, FastAPI) để minh họa pipeline cloud ML với chi phí thấp — phù hợp chạy thử **~30 phút** trong giờ Free Tier (nếu tài khoản đủ điều kiện).

---

## Phần 1: Chuẩn bị tài khoản AWS và thiết lập IAM

### Bước 1.1: Truy cập AWS Console
1. Đăng nhập [AWS Management Console](https://console.aws.amazon.com/).
2. Gõ **IAM** → **IAM**.

### Bước 1.2: Tạo IAM Group và gắn quyền
1. **User groups** → **Create group** → tên `AI-Lab-Group`.
2. **Attach permissions policies**, chọn:
   - `AmazonEC2FullAccess` — tạo instance, security group trong VPC mặc định.
   - `IAMFullAccess` — Terraform tạo IAM role + instance profile (SSM cho EC2).
3. **Create user group**.

### Bước 1.3: Tạo IAM User và Access Keys
1. **Users** → **Create user** → `ai-lab-user` → gắn group `AI-Lab-Group`.
2. Tab **Security credentials** → **Create access key** (CLI) → lưu **Access key ID** và **Secret access key**.

### Bước 1.4: Default VPC
Terraform dùng **VPC mặc định** của region. Trong **VPC** → **Your VPCs**, đảm bảo có VPC có cột **Default VPC** = **Yes**. Nếu bạn đã xóa default VPC, cần tạo lại hoặc đổi code (không nằm trong phạm vi hướng dẫn ngắn này).

**Lưu ý Free Tier / Paid plan:** `t3.micro` thường nằm trong Free Tier; nếu tài khoản **Free account plan** (sau 15/7/2025) chặn dịch vụ trả phí, có thể cần **Upgrade Paid plan** (vẫn có thể không tốn thêm nếu chỉ dùng trong giờ free và chưa vượt hạn mức). Xem Billing → Free Tier / Account plan.

---

## Phần 2: Cấu hình môi trường local

### Bước 2.1: AWS CLI
```bash
aws configure
```
- **Default region**: `us-east-1` (khuyến nghị; trùng với `var.aws_region` trong Terraform).

### Bước 2.2: Hugging Face (không bắt buộc cho track CPU này)
Lab CPU **không** cần token Hugging Face. (Nếu bạn mở rộng sau này sang model HF, hãy tự thêm biến Terraform.)

---

## Phần 3: Triển khai Terraform

Kiến trúc hiện tại:
- **1× EC2** `t3.micro` (có thể đổi bằng `TF_VAR_ec2_instance_type`) trong subnet public của **default VPC**.
- **Security group**: mở cổng **8000** (HTTP API).
- **IAM instance profile**: quyền **SSM** (tùy chọn: `aws ssm start-session` vào máy không cần SSH key).

### Bước 3.1
```bash
cd terraform
terraform init
```

### Bước 3.2 (tùy chọn)
Có thể đặt region / loại máy qua biến môi trường hoặc file `.env` rồi nạp vào shell (xem `.env.example`).

### Bước 3.3
```bash
terraform apply
```
Thời gian thường **vài phút** (không còn NAT/ALB). Sau khi apply xong, đợi thêm **~2–5 phút** để **user-data** cài `pip` và khởi động systemd service.

---

## Phần 4: Kiểm tra API

Outputs gồm `health_url` và `predict_example`. Ví dụ:

```bash
curl -s "$(terraform output -raw health_url)"
```

Gọi dự đoán (4 đặc trưng Iris: sepal length/width, petal length/width):

```bash
curl -s -X POST "http://<PUBLIC_IP>:8000/predict" \
  -H "Content-Type: application/json" \
  -d '{"features":[5.1,3.5,1.4,0.2]}'
```

**Gợi ý:** Dùng `terraform output` để lấy IP/URL chính xác theo state hiện tại.

---

## Phần 5: Tiêu chí nộp bài (gợi ý chỉnh theo giảng viên)

1. Screenshot **curl** tới `/health` và `/predict` thành công.
2. Screenshot **Billing / Cost Explorer** (EC2 nhỏ — vẫn nên kiểm tra).
3. Ghi **thời gian** từ `terraform apply` đến response `/health` OK (mục tiêu thực tế: vài phút).
4. Nén mã Terraform đã chạy thành công.

---

## Phần 6: Dọn dẹp

Dù `t3.micro` rẻ hoặc nằm Free Tier, **vẫn nên `terraform destroy`** sau khi xong.

```bash
terraform destroy
```

Xác nhận `Destroy complete!`.
