#header added on 21st April 2026
#provider "aws" {
#  region = var.aws_region
#}

# -------------------------
# VPC + Subnets
# -------------------------
resource "aws_vpc" "eks_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = { Name = "eks-vpc" }
}

#resource "aws_subnet" "public_a" {
#  vpc_id                  = aws_vpc.eks_vpc.id
#  cidr_block              = "10.0.1.0/24"
#  availability_zone       = "ap-south-2a"
#  map_public_ip_on_launch = true
#  tags = { Name = "eks-public-a" }
#}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.eks_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-south-2b"
  map_public_ip_on_launch = true
  tags = { Name = "eks-public-b" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.eks_vpc.id
  tags   = { Name = "eks-igw" }
}

#resource "aws_route_table" "public_rt" {
#  vpc_id = aws_vpc.eks_vpc.id
#  route {
#    cidr_block = "0.0.0.0/0"
#    gateway_id = aws_internet_gateway.igw.id
#  }
#  tags = { Name = "eks-public-rt" }
#}

#resource "aws_route_table_association" "public_a" {
#  subnet_id      = aws_subnet.public_a.id
#  route_table_id = aws_route_table.public_rt.id
#}
#
#resource "aws_route_table_association" "public_b" {
#  subnet_id      = aws_subnet.public_b.id
#  route_table_id = aws_route_table.public_rt.id
#}

# -------------------------
# IAM Roles
# -------------------------
resource "aws_iam_role" "eks_role" {
  name = "eks-cluster-role-v2"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "eks.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  role       = aws_iam_role.eks_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_iam_role_policy_attachment" "eks_service_policy" {
  role       = aws_iam_role.eks_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSServicePolicy"
}

resource "aws_iam_role" "eks_node_role" {
  name = "eks-node-role-v2"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "eks_worker_node_policy" {
  role       = aws_iam_role.eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "eks_cni_policy" {
  role       = aws_iam_role.eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "ec2_container_registry_read_only" {
  role       = aws_iam_role.eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# -------------------------
# EKS Cluster + Node Group
# -------------------------
resource "aws_eks_cluster" "calc_world" {
  name     = "calc-world-cluster"
  role_arn = aws_iam_role.eks_role.arn

  vpc_config {
    subnet_ids = [aws_subnet.public_a.id, aws_subnet.public_b.id]
  }
}

resource "aws_eks_node_group" "calc_world_nodes" {
  cluster_name    = aws_eks_cluster.calc_world.name
  node_group_name = "calc-world-nodes"
  node_role_arn   = aws_iam_role.eks_node_role.arn
  subnet_ids      = [aws_subnet.public_a.id, aws_subnet.public_b.id]

  scaling_config {
    desired_size = 1
    max_size     = 2
    min_size     = 1
  }
}


# Security group for Jenkins
#resource "aws_security_group" "jenkins_sg" {
#  name        = "jenkins-sg"
#  description = "Allow Jenkins web and SSH"
#  vpc_id      = aws_vpc.eks_vpc.id
#
#  ingress {
#    description = "Jenkins Web UI"
#    from_port   = 8080
#    to_port     = 8080
#    protocol    = "tcp"
#    cidr_blocks = ["0.0.0.0/0"]
#  }
#
#  ingress {
#    description = "SSH"
#    from_port   = 22
#    to_port     = 22
#    protocol    = "tcp"
#    cidr_blocks = ["0.0.0.0/0"]
#  }
#
#  egress {
#    from_port   = 0
#    to_port     = 0
#    protocol    = "-1"
#    cidr_blocks = ["0.0.0.0/0"]
#  }
#}

# EC2 instance for Jenkins
#resource "aws_instance" "jenkins_sg" {
#  ami           = "ami-0a162bb3d7a786dcc" # Amazon Linux 2 (update for your region)
#  instance_type = "t3.micro"
#  subnet_id     = aws_subnet.public_a.id
#  vpc_security_group_ids = [aws_security_group.jenkins_sg.id]
#
#  user_data = <<-EOF
#              #!/bin/bash
#              yum update -y
#              amazon-linux-extras install java-openjdk11 -y
#              wget -O /etc/yum.repos.d/jenkins.repo \
#                https://pkg.jenkins.io/redhat-stable/jenkins.repo
#              rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io.key
#              yum install jenkins -y
#              systemctl enable jenkins_sg
#              systemctl start jenkins_sg
#              EOF
#
#  tags = {
#    Name = "Jenkins-Server"
#  }
#}
resource "aws_key_pair" "jenkins_key" {
  key_name   = "jenkins-key"
  public_key = file("jenkins-key.pub")
}
resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.eks_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "ap-south-2a"

  tags = {
    Name = "public-a"
  }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.eks_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "public-rt"
  }
}
<<<<<<< HEAD
resource "aws_route_table_association" "public_a_assoc" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public_rt.id
}

#resource "aws_instance" "jenkins" {
#  ami                         = "ami-0a162bb3d7a786dcc"
#  instance_type               = "t3.micro"
#  subnet_id                   = aws_subnet.public_a.id
#  key_name                    = aws_key_pair.jenkins_key.key_name
#  associate_public_ip_address = true
#
#  vpc_security_group_ids = [
#    aws_security_group.jenkins_sg.id
#  ]
#
#  user_data = <<-EOF
#    #!/bin/bash
#    yum update -y
#    amazon-linux-extras install java-openjdk11 -y
#    wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
#    rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io.key
#    yum install jenkins -y
#    systemctl enable jenkins
#    systemctl start jenkins
#  EOF
#
#  tags = {
#    Name = "jenkins-server"
#  }
#}
#resource "aws_security_group" "jenkins_sg" {
#  name   = "jenkins-sg"
#  vpc_id = aws_vpc.eks_vpc.id
#
#  ingress {
#    description = "SSH"
#    from_port   = 22
#    to_port     = 22
#    protocol    = "tcp"
#    cidr_blocks = ["0.0.0.0/0"]
#  }
#
#  ingress {
#    description = "Jenkins UI"
#    from_port   = 8080
#    to_port     = 8080
#    protocol    = "tcp"
#    cidr_blocks = ["0.0.0.0/0"]
#  }
#
#  egress {
#    from_port   = 0
#    to_port     = 0
#    protocol    = "-1"
#    cidr_blocks = ["0.0.0.0/0"]
#  }
#}
#
=======
>>>>>>> a9a5da4f5b302d2fc923f6f0ce4dd07782151137
