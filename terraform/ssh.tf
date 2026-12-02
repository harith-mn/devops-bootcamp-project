# keypair
resource "tls_private_key" "ssh_key" {
  algorithm = "ED25519"
}

# public key
resource "aws_key_pair" "ansible_ssh_key_pub" {
  key_name   = "ansible-ssh-key"
  public_key = tls_private_key.ssh_key.public_key_openssh
}

## for ssm-send-key.sh after terraform apply ##
# private key (encoded)
output "ans_private_key_b64" {
  value     = base64encode(tls_private_key.ssh_key.private_key_openssh)
  sensitive = true
}
# ansible controller instance id
output "ans_ctrl_instance_id" {
  value = aws_instance.ansible_controller.id
}

# resource "local_sensitive_file" "ansible_ssh_key_priv" {
#   content         = tls_private_key.ssh_key.private_key_openssh
#   filename        = "${path.module}/keys/id_ed25519"
#   file_permission = "0600"
# }
