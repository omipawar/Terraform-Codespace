resource "aws_vpc" "vpc1" {
  tags = {
    Name = "my-vpc"
  }
  cidr_block = var.vpc-cidr-block
}

resource "aws_subnet" "pub-sub" {
  vpc_id = aws_vpc.vpc1.id
  availability_zone = var.pub-subnet-az
  cidr_block = var.public-subnet-cidr
  map_public_ip_on_launch = true
  tags = {
    Name= "public-subnet"
  }
}

resource "aws_subnet" "pri-sub" {
  vpc_id = aws_vpc.vpc1.id
  availability_zone = var.pri-subnet-az
  cidr_block = var.private-subnet-cidr
  map_public_ip_on_launch = false
  tags = {
    Name = "private-subnet"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc1.id
  tags = {
    Name = "my-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.vpc1.id
  route {
    cidr_block = var.all-routes
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = {
    Name = "public-rt"
  }
}

resource "aws_route_table_association" "pub-association" {
  subnet_id = aws_subnet.pub-sub.id
  route_table_id = aws_route_table.public.id
}

# resource "aws_eip" "one" {
#   domain = "vpc"
# }

# resource "aws_nat_gateway" "nat1" {
#   allocation_id = aws_eip.one.id
#   subnet_id = aws_subnet.pub-sub.id
#   tags = {
#     Name = "my-nat-gw"
#   }
# }

# resource "aws_route_table" "private-rt" {
#   vpc_id = aws_vpc.vpc1.id
#   route {
#     cidr_block = var.all-routes
#     nat_gateway_id = aws_nat_gateway.nat1.id
#   }
#   tags = {
#     Name = "private-route-table"
#   }
# }

# resource "aws_route_table_association" "pri-association" {
#   subnet_id = aws_subnet.pri-sub.id
#   route_table_id = aws_route_table.private-rt.id
# }

resource "aws_security_group" "tf-sg" {   
  name = "tf-security-group"
  vpc_id = aws_vpc.vpc1.id

  ingress {
    from_port = 22
    to_port = 22
    protocol = "TCP"
    cidr_blocks = [ var.all-routes ]
  }

  ingress {
    from_port = 80
    to_port = 80
    protocol = "TCP"
    cidr_blocks = [ var.all-routes ]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = [ var.all-routes ]
  }
}

resource "aws_instance" "pub-instance" {
  tags = {
    Name = "my-pub-instance"
  }
  ami = var.ami-id
  instance_type = var.instance-type
  key_name = var.keyName
  subnet_id = aws_subnet.pub-sub.id
  vpc_security_group_ids = [ aws_security_group.tf-sg.id ]
  user_data = <<-EOF
  #!/bin/bash
  sudo -i
  apt update -y
  apt install apache2 -y
  systemctl start apache2
  systemctl enable apache2
  echo "Hello from terraform" > /var/www/html/index.html
  EOF
}

# resource "aws_instance" "pri-instance" {
#   tags = {
#     Name = "private-instance"
#   }
#   ami = var.ami-id
#   key_name = var.keyName
#   subnet_id = aws_subnet.pri-sub.id
#   vpc_security_group_ids = [aws_security_group.tf-sg.id]
#   instance_type = var.instance-type
# }