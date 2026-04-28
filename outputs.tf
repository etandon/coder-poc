output "coder_url" {
  value = "http://${aws_eip.coder.public_ip}.sslip.io"
}

output "wildcard_access_url" {
  value = "http://*.${aws_eip.coder.public_ip}.sslip.io"
}

output "ssh_command" {
  value = "ssh -i ${path.module}/coder-key.pem ubuntu@${aws_eip.coder.public_ip}"
}

output "public_ip" {
  value = aws_eip.coder.public_ip
}
