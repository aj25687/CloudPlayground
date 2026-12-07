#amazonMachineImage
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] #id for ubuntu

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_vpc" "default" {
  default = true
}

data "aws_security_group" "default" {
  vpc_id = data.aws_vpc.default.id
  name   = "default"
}

# firewall stuff
resource "aws_security_group_rule" "allow_http" {
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = data.aws_security_group.default.id
}

#ec2
resource "aws_instance" "web_server" {
  ami                    = data.aws_ami.ubuntu.id 
  instance_type          = "t3.micro"
  key_name               = "webpg" 
  vpc_security_group_ids = [data.aws_security_group.default.id]

  user_data = <<-EOF
              #!/bin/bash
              sudo apt-get update -y

              sudo apt-get install -y python3 python3-stdlib

              mkdir -p /home/ubuntu/app
              cd /home/ubuntu/app

              cat << 'HTML' > index.html
              ${file("${path.module}/index.html")}
              HTML

              sudo nohup python3 -m http.server 80 > /dev/null 2>&1 &
              EOF

  tags = {
    Name = "web-server-pg"
  }
}

output "website_url" {
  description = "The public web address of your live website"
  value       = "http://${aws_instance.web_server.public_ip}"
}