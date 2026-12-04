# keypair
resource "tls_private_key" "ssh_key" {
  algorithm = "ED25519"
}

# public key
resource "aws_key_pair" "ansible_ssh_key_pub" {
  key_name   = "ansible-ssh-key"
  public_key = tls_private_key.ssh_key.public_key_openssh
}

# private key
resource "local_sensitive_file" "ansible_ssh_key_priv" {
  content         = tls_private_key.ssh_key.private_key_openssh
  filename        = "${path.module}/../tmp/id_ed25519"
  file_permission = "0600"
}
