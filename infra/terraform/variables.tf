variable "prefix" {
  description = "Tiền tố đặt tên tài nguyên"
  type        = string
  default     = "obs-lab"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "Southeast Asia" # Singapore, gần VN nhất
}

variable "vm_size" {
  description = "Kích thước VM. B2s (2 vCPU/4GB RAM) đủ chạy 6 container cùng lúc."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Username SSH vào VM"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Đường dẫn public key SSH (tạo bằng: ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa)"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "allowed_source_ip" {
  description = "IP của bạn dạng CIDR, vd 123.45.67.89/32. Lấy IP hiện tại bằng: curl -s https://api.ipify.org. KHÔNG để '*' hoặc '0.0.0.0/0' vì sẽ public port cho cả internet."
  type        = string
}
