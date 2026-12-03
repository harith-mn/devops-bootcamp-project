data "aws_ami" "my_ami" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

data "aws_iam_instance_profile" "my_ssm_profile" {
  name = "EC2-SSM-Role"
}

resource "aws_instance" "web_server" {
  ami                    = data.aws_ami.my_ami.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.my_public_subnet_1.id
  private_ip             = "10.0.0.5"
  vpc_security_group_ids = [aws_security_group.my_public_sg.id]
  iam_instance_profile   = data.aws_iam_instance_profile.my_ssm_profile.name
  key_name               = aws_key_pair.ansible_ssh_key_pub.key_name

  tags = {
    Name = "web-server"
  }
}

resource "aws_instance" "ansible_controller" {
  ami                    = data.aws_ami.my_ami.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.my_private_subnet_1.id
  private_ip             = "10.0.0.135"
  vpc_security_group_ids = [aws_security_group.my_private_sg.id]
  iam_instance_profile   = data.aws_iam_instance_profile.my_ssm_profile.name
  key_name               = aws_key_pair.ansible_ssh_key_pub.key_name

  user_data = templatefile("${path.module}/scripts/bootstrap-ans-controller.sh", {
    target_user = "ubuntu"
    # ssh_key = 
  })
  user_data_replace_on_change = true

  tags = {
    Name = "ansible-controller"
  }
}

resource "aws_instance" "monitoring_server" {
  ami                    = data.aws_ami.my_ami.id
  instance_type          = "t3.small"
  subnet_id              = aws_subnet.my_private_subnet_1.id
  private_ip             = "10.0.0.136"
  vpc_security_group_ids = [aws_security_group.my_private_sg.id]
  iam_instance_profile   = data.aws_iam_instance_profile.my_ssm_profile.name
  key_name               = aws_key_pair.ansible_ssh_key_pub.key_name

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name = "monitoring-server"
  }
}

resource "aws_eip" "my_eip_web" {
  instance = aws_instance.web_server.id
  domain   = "vpc"
}
