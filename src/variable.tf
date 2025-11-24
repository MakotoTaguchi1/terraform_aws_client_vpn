variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-northeast-1"
}

variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
  default     = "test-taguchi-client-vpn"
}

# 既存 VPC / Subnet
variable "vpc_id" {
  description = "Existing VPC ID"
  type        = string
}

variable "target_subnet_id" {
  description = "Private subnet ID that has a route to the NAT Gateway"
  type        = string
  # Client VPN を関連付けた subnet（NAT への 0.0.0.0/0 ルートがあること）
}

# クライアントCIDR（VPC / 自宅LAN と重複しない private レンジ）
variable "client_cidr_block" {
  description = "Client IPv4 CIDR block for Client VPN"
  type        = string
  default     = "172.31.0.0/22"
}

# 手動作成した ACM ARN
variable "server_certificate_arn" {
  description = "ACM ARN for the Client VPN server certificate"
  type        = string
}

variable "default_tags" {
  description = "Default tags for all resources"
  type        = map(string)
  default = {
    System = "client-vpn"
    Owner  = "taguchimakoto"
  }
}
