resource "aws_instance" "Food_App" {
  ami           = data.aws_ami.latest_amz_lnx.id
  instance_type = "t3.micro"
  key_name = "aws_keypair"
   user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y java-11-openjdk docker git
    systemctl start docker
    systemctl enable docker
    usermod -aG docker ec2-user

    wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
    rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io.key
    yum install -y jenkins
    systemctl start jenkins
    systemctl enable jenkins
  EOF

  tags = {
    Name = "Food_App"
  }
}


# 2. Create the Security Group
resource "aws_security_group" "web_access" {
  name        = "web-server-sg"
  description = "Allow SSH, HTTP, and custom port 8080"
  vpc_id      = data.aws_vpc.default.id


  # Inbound Rule: SSH (22)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # **IMPORTANT: Change this to your specific IP address or a trusted range!**
  }

  # Inbound Rule: HTTP (80)
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Typically open for web servers
  }

  # Inbound Rule: Custom Web/App (8080)
  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Adjust as needed for your applications
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }
}



