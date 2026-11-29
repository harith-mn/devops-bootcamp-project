output "web_server_public_ip" {
  value = aws_eip.my_eip_web.public_ip
}

output "ansible_controller_ssm" {
  value = "aws ssm start-session --target ${aws_instance.my_server_1.id}"
}

output "ansible_controller_ssm" {
  value = "aws ssm start-session --target ${aws_instance.my_server_2.id}"
}

output "ansible_controller_ssm" {
  value = "aws ssm start-session --target ${aws_instance.my_server_3.id}"
}
