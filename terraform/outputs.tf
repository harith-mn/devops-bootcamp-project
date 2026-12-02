output "cloud_init_log_check" {
  value = "sudo tail -n 30 /var/log/cloud-init-output.log"
}

output "ansible_controller_ssm" {
  value = "aws ssm start-session --target ${aws_instance.ansible_controller.id}"
}

output "web_server_public_ip" {
  value = aws_eip.my_eip_web.public_ip
}

output "web_server_ssm" {
  value = "aws ssm start-session --target ${aws_instance.web_server.id}"
}

output "monitoring_server_ssm" {
  value = "aws ssm start-session --target ${aws_instance.monitoring_server.id}"
}
