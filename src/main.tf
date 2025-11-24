terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

#----------------------------------
# Client VPN 用 セキュリティグループ
#----------------------------------
resource "aws_security_group" "client_vpn" {
  name        = "${var.name_prefix}-client-vpn-sg"
  description = "Security group for Client VPN endpoint"
  vpc_id      = var.vpc_id

  # inbound ルールはなし（0 個）で OK

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic from Client VPN"
  }

  tags = merge(
    var.default_tags,
    {
      Name = "${var.name_prefix}-client-vpn-sg"
    }
  )
}

#----------------------------------
# Client VPN Endpoint 本体
#----------------------------------
resource "aws_ec2_client_vpn_endpoint" "this" {
  description            = "${var.name_prefix}-client-vpn-endpoint"
  server_certificate_arn = var.server_certificate_arn

  client_cidr_block = var.client_cidr_block

  split_tunnel        = false
  transport_protocol  = "udp"
  vpn_port            = 443
  session_timeout_hours = 10

  vpc_id             = var.vpc_id
  security_group_ids = [aws_security_group.client_vpn.id]

  authentication_options {
    type                       = "certificate-authentication"
  }

  # ログはとりあえず無効（必要なら CloudWatch Log Group 作って有効化）
  connection_log_options {
    enabled = false
    # cloudwatch_log_group  = aws_cloudwatch_log_group.client_vpn.name
    # cloudwatch_log_stream = aws_cloudwatch_log_stream.client_vpn.name
  }

  dns_servers = [] # OS 既定を使用（Route53 Resolver など使うならここに設定）

  tags = merge(
    var.default_tags,
    {
      Name = "${var.name_prefix}-client-vpn-endpoint"
    }
  )
}

#----------------------------------
# NAT のあるプライベートサブネットとの関連付け
#----------------------------------
resource "aws_ec2_client_vpn_network_association" "this" {
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.this.id
  subnet_id              = var.target_subnet_id
}

#----------------------------------
# ルート：0.0.0.0/0 を NAT 側サブネットへ
#----------------------------------
resource "aws_ec2_client_vpn_route" "internet" {
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.this.id

  destination_cidr_block = "0.0.0.0/0"
  target_vpc_subnet_id   = var.target_subnet_id

  depends_on = [aws_ec2_client_vpn_network_association.this]
}

#----------------------------------
# 承認ルール：0.0.0.0/0 を全ユーザに許可
#----------------------------------
resource "aws_ec2_client_vpn_authorization_rule" "internet" {
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.this.id

  target_network_cidr = "0.0.0.0/0"

  authorize_all_groups = true
  description          = "Allow all clients to access Internet via NAT"

  depends_on = [aws_ec2_client_vpn_network_association.this]
}