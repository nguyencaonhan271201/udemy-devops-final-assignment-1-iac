output "bastion_host_public_ip_addr" {
  value = aws_eip.bastion_eip.public_ip
}

output "bastion_host_private_ip_addr" {
  value = aws_instance.bastion_host.private_ip
}
