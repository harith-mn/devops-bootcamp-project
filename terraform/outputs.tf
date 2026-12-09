## Server access ##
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

## For script runs ##
output "ansible_controller_id" {
  value = aws_instance.ansible_controller.id
}

variable "s3" {
  description = "value"
  type = string
  default = "devops-bootcamp-terraform-harith-mn"
}

output "s3_bucket_name" {
  value = var.s3
}
