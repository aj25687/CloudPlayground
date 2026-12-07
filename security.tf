#more firewalls n stuff
resource "aws_security_group" "allow_web" {
  name        = "allow_web_traffic"
  description = "Inbound HTTP and all outbound"
  vpc_id      = aws_vpc.main.id
#in=ingress, what can go in
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  #e=exit, what goes out
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # -1 means all protocols
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "allow-web-sg"
  }
}