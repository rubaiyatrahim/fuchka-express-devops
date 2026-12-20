data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_vpc" "default" {
  default = true
}

resource "aws_subnet" "eid_rush_public" {
  vpc_id                  = data.aws_vpc.default.id
  cidr_block              = "172.31.250.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    Name    = "fuchka-eid-rush-public-subnet"
    Owner   = var.owner
    Project = "fuchka-express"
  }
}

resource "aws_internet_gateway" "eid_rush_igw" {
  vpc_id = data.aws_vpc.default.id

  tags = {
    Name    = "fuchka-eid-rush-igw"
    Owner   = var.owner
    Project = "fuchka-express"
  }
}

resource "aws_route_table" "eid_rush_rt" {
  vpc_id = data.aws_vpc.default.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.eid_rush_igw.id
  }

  tags = {
    Name    = "fuchka-eid-rush-rt"
    Owner   = var.owner
    Project = "fuchka-express"
  }
}

resource "aws_route_table_association" "eid_rush_rta" {
  subnet_id      = aws_subnet.eid_rush_public.id
  route_table_id = aws_route_table.eid_rush_rt.id
}

resource "aws_security_group" "eid_rush_sg" {
  name        = "fuchka-eid-rush-sg"
  description = "Security Group for Fuchka Express Eid Rush EC2"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Zabbix Agent"
    from_port   = 10050
    to_port     = 10050
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "fuchka-eid-rush-sg"
    Owner   = var.owner
    Project = "fuchka-express"
  }
}

resource "aws_instance" "eid_rush" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.eid_rush_public.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.eid_rush_sg.id]

  user_data = <<-USERDATA
    #!/bin/bash
    set -e
    apt-get update -y
    apt-get install -y wget

    # Install Zabbix Agent 2 (7.0 LTS)
    wget -q https://repo.zabbix.com/zabbix/7.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_latest_7.0+ubuntu24.04_all.deb
    dpkg -i zabbix-release_latest_7.0+ubuntu24.04_all.deb
    apt-get update -y
    apt-get install -y zabbix-agent2

    # Configure for active auto-registration
    sed -i "s/^Server=.*/Server=${var.zabbix_server_host}/" /etc/zabbix/zabbix_agent2.conf
    sed -i "s/^ServerActive=.*/ServerActive=${var.zabbix_server_host}:10051/" /etc/zabbix/zabbix_agent2.conf
    sed -i "s/^Hostname=.*/# Hostname=/" /etc/zabbix/zabbix_agent2.conf
    echo "HostnameItem=system.hostname" >> /etc/zabbix/zabbix_agent2.conf
    echo "HostMetadata=eid-rush-ec2" >> /etc/zabbix/zabbix_agent2.conf

    systemctl enable zabbix-agent2
    systemctl restart zabbix-agent2
  USERDATA

  tags = {
    Name    = "fuchka-eid-rush-server"
    Owner   = var.owner
    Project = "fuchka-express"
    Event   = "Chand-Raat"
  }
}
