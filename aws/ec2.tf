data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "tls_private_key" "ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "kp" {
  key_name   = var.key_pair_name
  public_key = tls_private_key.ssh_key.public_key_openssh
}

resource "local_file" "private_key" {
  content  = tls_private_key.ssh_key.private_key_pem
  filename = "${path.module}/infra-aws-key.pem"
  file_permission = "0600"
}


resource "aws_instance" "public_ec2" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public[0].id
  associate_public_ip_address = true
  vpc_security_group_ids = [aws_security_group.public_sg.id]
  key_name               = aws_key_pair.kp.key_name
  iam_instance_profile   = aws_iam_instance_profile.ec2_instance_profile.name

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd awscli
              systemctl enable httpd
              echo "<h1>Public EC2 - Terraform Demo</h1>" > /var/www/html/index.html
              systemctl start httpd
              EOF

  tags = { Name = "${var.project_name}-public-ec2" }
}

resource "aws_instance" "private_ec2" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private[0].id
  associate_public_ip_address = false
  vpc_security_group_ids = [aws_security_group.private_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_instance_profile.name
  key_name               = aws_key_pair.kp.key_name

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y awscli
              # Example: write a file and upload to S3 (role has permission)
              echo "${var.sample_file_content}" > /tmp/from-private-ec2.txt
              aws s3 cp /tmp/from-private-ec2.txt s3://${aws_s3_bucket.sample_bucket.id}/from-private-ec2.txt
              EOF

  tags = { Name = "${var.project_name}-private-ec2" }
}