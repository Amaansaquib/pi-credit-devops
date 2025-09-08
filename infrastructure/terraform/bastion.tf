# Get latest Amazon Linux 2 AMI dynamically
data "aws_ssm_parameter" "amazon_linux_2_ami" {
  name = "/aws/service/ami-amazon-linux-latest/amzn2-ami-hvm-x86_64-gp2"
}

# Key Pair (you'll need to create this separately)
data "aws_key_pair" "main" {
  key_name = var.key_pair_name
}

# Bastion Host
resource "aws_instance" "bastion" {
  ami                    = data.aws_ssm_parameter.amazon_linux_2_ami.value
  instance_type          = "t3.micro"
  key_name              = data.aws_key_pair.main.key_name
  subnet_id             = aws_subnet.public[0].id
  vpc_security_group_ids = [aws_security_group.bastion.id]

  # User data to configure the bastion host
  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y aws-cli amazon-ssm-agent
              systemctl enable amazon-ssm-agent
              systemctl start amazon-ssm-agent
              EOF

  # Enable detailed monitoring
  monitoring = true

  # Root block device configuration
  root_block_device {
    volume_type           = "gp3"
    volume_size          = 20
    delete_on_termination = true
    encrypted            = true
  }

  tags = {
    Name = "${var.project_name}-bastion"
    Role = "Bastion Host"
  }
}

# Elastic IP for bastion host (optional but recommended)
resource "aws_eip" "bastion" {
  instance = aws_instance.bastion.id
  domain   = "vpc"

  tags = {
    Name = "${var.project_name}-bastion-eip"
  }

  depends_on = [aws_internet_gateway.main]
}

# IAM role for bastion host (for Systems Manager access)
resource "aws_iam_role" "bastion_role" {
  name = "${var.project_name}-bastion-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-bastion-role"
  }
}

# Attach Systems Manager policy to bastion role
resource "aws_iam_role_policy_attachment" "bastion_ssm_policy" {
  role       = aws_iam_role.bastion_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Instance profile for bastion host
resource "aws_iam_instance_profile" "bastion_profile" {
  name = "${var.project_name}-bastion-profile"
  role = aws_iam_role.bastion_role.name
}
