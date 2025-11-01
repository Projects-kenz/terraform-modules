resource "aws_key_pair" "deployer" {
  key_name   = "${var.project_name}-deployer-keypair"
  public_key = file(var.public_key_path)

  tags = merge(var.tags, {
    Name = "${var.project_name}-deployer-keypair"
  })
}

resource "aws_security_group" "bastion" {
  name        = "${var.project_name}-bastion-sg"
  description = "Security group for bastion host"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.project_name}-bastion-sg"
  })

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "bastion" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.public_subnet_ids[0]
  key_name               = aws_key_pair.deployer.key_name
  associate_public_ip_address = true
  vpc_security_group_ids = [aws_security_group.bastion.id]

  user_data = file(var.user_data_path)

  tags = merge(var.tags, {
    Name = "${var.project_name}-bastion"
  })

  depends_on = [var.vpc_dependencies]
}