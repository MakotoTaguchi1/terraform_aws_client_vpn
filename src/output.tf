output "client_vpn_endpoint_id" {
  description = "ID of the created Client VPN endpoint"
  value       = aws_ec2_client_vpn_endpoint.this.id
}

output "client_vpn_endpoint_dns_name" {
  description = "DNS name of the Client VPN endpoint"
  value       = aws_ec2_client_vpn_endpoint.this.dns_name
}

output "client_vpn_security_group_id" {
  description = "Security group ID attached to the Client VPN endpoint"
  value       = aws_security_group.client_vpn.id
}