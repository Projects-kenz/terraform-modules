resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr
  tags = merge(var.tags, {
    Name = "${var.project_name}-vpc"
  })
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags = merge(var.tags, {
    Name = "${var.project_name}-igw"
  })
}

resource "aws_subnet" "public" {
  count                   = length(var.public_subnet_cidr)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = merge(var.tags, {
    Name = "${var.project_name}-public-subnet-${count.index + 1}"
  })
}

resource "aws_subnet" "private" {
  count                   = length(var.private_subnet_cidr)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_cidr[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = merge(var.tags, {
    Name = "${var.project_name}-private-subnet-${count.index + 1}"
  })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-public-rt"
  })
}

resource "aws_route_table_association" "public" {
  count          = length(aws_subnet.public)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_eip" "nat" {
  tags = merge(var.tags, {
    Name = "${var.project_name}-eip-nat"
  })
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id
  depends_on    = [aws_eip.nat]

  tags = merge(var.tags, {
    Name = "${var.project_name}-nat-gw"
  })
}

resource "aws_route_table" "private" {
  vpc_id     = aws_vpc.main.id
  depends_on = [aws_nat_gateway.nat]

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-private-rt"
  })
}

resource "aws_route_table_association" "private" {
  count          = length(aws_subnet.private)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}



#----------
    resource "aws_network_acl" "public_nacl" {
        vpc_id = aws_vpc.main.id
        subnet_ids = aws_subnet.public[*].id
        tags = {
            Name = "${var.project_name}-public-nacl"
            project= var.project_name
            managedby = "terraform"
        
        }
        ingress {
            protocol   = "tcp"
            rule_no    = 100
            action     = "allow"
            cidr_block = "0.0.0.0/0"
            from_port  = 80             
            to_port    = 80
        }
        ingress {
            protocol   = "tcp"
            rule_no    = 105
            action     = "allow"
            cidr_block = "0.0.0.0/0"
            from_port  = 443    
            to_port    = 443
        }

        ingress {
            protocol   = "tcp"
            rule_no    = 110
            action     = "allow"
            cidr_block = "0.0.0.0/0"
            from_port  = 22
            to_port    = 22
        }

        ingress {
            protocol   = "tcp"
            rule_no    = 120
            action     = "allow"
            cidr_block = "0.0.0.0/0"
            from_port  = 8080
            to_port    = 8080
        }
      
        ingress {
            protocol   = "tcp"
            rule_no    = 125
            action     = "allow"
            cidr_block = "0.0.0.0/0"
            from_port  = 1024
            to_port    = 65535
        }
        

        egress {
                protocol   = "tcp"
                rule_no    = 200
                action     = "allow"
                cidr_block = "0.0.0.0/0"
                from_port  = 1024
                to_port    = 65535
        }
        egress {
                protocol   = "tcp"
                rule_no    = 205
                action     = "allow"
                cidr_block = "0.0.0.0/0"
                from_port  = 443
                to_port    = 443
            }
        egress{
            protocol="tcp"
            rule_no = 210
            action = "allow"
            cidr_block = var.private_subnet_cidr[0]
            from_port = 22
            to_port = 22
        }
        egress{
            protocol="tcp"
            rule_no = 215
            action = "allow"
            cidr_block = var.private_subnet_cidr[1]
            from_port = 22
            to_port = 22
        }

        egress{
            protocol="tcp"
            rule_no = 220
            action = "allow"
            cidr_block = var.vpc_cidr
            from_port = 0
            to_port = 65535
        }
        egress{
            protocol="tcp"
            rule_no = 208
            action = "allow"
            cidr_block = "0.0.0.0/0"
            from_port = 80
            to_port = 80
        }
    }


    #------------------------------------------------------------------------------------------------------------------------------
    resource "aws_network_acl" "private_nacl" {
    vpc_id     = aws_vpc.main.id
    subnet_ids = aws_subnet.private[*].id

    tags = {
        Name      = "${var.project_name}-private-nacl"
        project   = var.project_name
        managedby = "terraform"
    }

    # --- Ingress ---

    # Allow return traffic from NAT Gateway (ephemeral ports) and traffic from ALB
    ingress {
        protocol   = "tcp"
        rule_no    = 100
        action     = "allow"
        cidr_block = var.public_subnet_cidr[0]
        from_port  = 0
        to_port    = 65535
    }
    ingress {
        protocol   = "tcp"
        rule_no    = 105
        action     = "allow"
        cidr_block = var.public_subnet_cidr[1]
        from_port  = 0
        to_port    = 65535
    }
  

    # Allow SSH (optional, if bastion connects)
    ingress {
        protocol   = "tcp"
        rule_no    = 110
        action     = "allow"
        cidr_block = var.public_subnet_cidr[0]
        from_port  = 22
        to_port    = 22
    }

    ingress {
        protocol   = "tcp"
        rule_no    = 115
        action     = "allow"
        cidr_block = var.public_subnet_cidr[1]
        from_port  = 22
        to_port    = 22
    }

# For return traffic from NAT and from Control Plane
    ingress {
        protocol   = "tcp"
        rule_no    = 120
        action     = "allow"
        cidr_block = "0.0.0.0/0"  
        from_port  = 1024
        to_port    = 65535
    }
      
    #for bastion and workernode(self)(whole VPC) to reach control plane
    ingress {
        protocol   = "tcp"
        rule_no    = 125
        action     = "allow"
        cidr_block = var.vpc_cidr
        from_port  = 443
        to_port    = 443
    }

    #Allow all private resources to private resources communication but we restrict in SG level
    ingress {
        protocol   = "-1"
        rule_no    = 130
        action     = "allow"
        cidr_block = var.private_subnet_cidr[0]
        from_port  = 0
        to_port    = 0
    }  
    ingress {
        protocol   = "-1"
        rule_no    = 135
        action     = "allow"
        cidr_block = var.private_subnet_cidr[1]
        from_port  = 0
        to_port    = 0
    } 


    # --- Egress ---

    # Allow toutbound traffic to entire vpc but we restrict at Security Group level
    egress {
        protocol   = "-1"
        rule_no    = 200
        action     = "allow"
        cidr_block = var.vpc_cidr
        from_port  = 0
        to_port    = 0
    }

    #
    egress {
         protocol   = "tcp"
        rule_no    = 205
        action     = "allow"
        cidr_block = "0.0.0.0/0"
        from_port  = 443
        to_port    = 443
    }
    egress {
        protocol   = "tcp"
        rule_no    = 210
        action     = "allow"
        cidr_block = "0.0.0.0/0" #can be removed if we dont use HTTP for any packages etc..
        from_port  = 80
        to_port    = 80
    }
    }
    