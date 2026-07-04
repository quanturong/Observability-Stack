# Provisioning Pipeline: Terraform + Ansible (Azure)

Pipeline triển khai observability stack lên một VM Azure, gồm hai giai đoạn:
Terraform provision hạ tầng (VM, network, security group), Ansible cấu hình
VM và deploy stack qua Docker Compose.

## Kiến trúc pipeline

```
terraform apply
      │
      ▼
Azure VM (Ubuntu 22.04) được tạo, NSG chỉ mở port cho IP xác định
      │
      ▼
ansible-playbook playbook.yml
      │  (SSH vào VM, cài Docker, copy code)
      ▼
docker compose up -d --build   (chạy tự động bởi Ansible)
      │
      ▼
Prometheus + Grafana + Loki + Jaeger + tiny-service chạy trên VM
```

## Yêu cầu

Toàn bộ lệnh dưới đây chạy trên máy local (không phải trong sandbox), cần
Azure CLI đăng nhập bằng tài khoản Azure for Students.

```bash
# Azure CLI
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash   # Linux
# macOS: brew install azure-cli | Windows: xem docs.microsoft.com

# Terraform: xem https://developer.hashicorp.com/terraform/install

# Ansible
pip install --user ansible
```

## Đăng nhập Azure

```bash
az login
az account list --output table
az account set --subscription "<SUBSCRIPTION_ID>"
```

## SSH key

```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""
```

## Provision VM bằng Terraform

```bash
cd infra/terraform
cp terraform.tfvars.example terraform.tfvars

# Lấy IP hiện tại để điền vào tfvars
curl -s https://api.ipify.org
# sửa terraform.tfvars: allowed_source_ip = "<IP_VỪA_LẤY>/32"

terraform init
terraform plan
terraform apply
```

Lấy IP VM sau khi apply:

```bash
terraform output vm_public_ip
```

## Deploy stack bằng Ansible

```bash
cd ../ansible
cp inventory.ini.example inventory.ini
# sửa inventory.ini: thay YOUR_VM_IP bằng IP vừa lấy

ansible-playbook playbook.yml
```

Playbook tự động: cài Docker + Compose plugin trên VM, copy `app`,
`prometheus`, `promtail`, `grafana`, `docker-compose.yml` lên VM, chạy
`docker compose up -d --build`.

VM có public IP nên nên đổi mật khẩu Grafana mặc định trước khi expose: SSH
vào VM, tạo file `.env` trong `project_dir` với `GF_SECURITY_ADMIN_PASSWORD=<mật
khẩu mạnh>`, rồi chạy lại `docker compose up -d` (playbook không tự copy `.env`).

## Truy cập stack qua IP VM

| Thành phần | URL |
|---|---|
| tiny-service | http://\<VM_IP\>:8000 |
| Prometheus | http://\<VM_IP\>:9090 |
| Grafana | http://\<VM_IP\>:3000 (admin/admin) |
| Jaeger | http://\<VM_IP\>:16686 |

NSG chỉ mở port cho đúng IP khai trong `allowed_source_ip`. Nếu đổi mạng
(vd chuyển từ wifi sang 4G), cần sửa lại NSG rule (`terraform apply` lại
với IP mới) hoặc tạm thời mở rộng rule để test.

## Hủy tài nguyên

VM chạy 24/7 sẽ tốn credit dù không dùng. Chi phí ước tính: Standard_B2s
ở Southeast Asia khoảng $0.04-0.05/giờ, cộng thêm Public IP Standard SKU
vài cent/giờ, đáng kể nếu cộng dồn cả tháng so với $100 credit sinh viên.

```bash
cd infra/terraform
terraform destroy
```
