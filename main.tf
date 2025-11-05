# provider section 

provider "aws" {
region = "us-east-1"
}

# creation of resources in aws services

resource "aws_instance" "label33" {    # where we mention label to easy identify
tags = {
Name = "terra-server"  #|| for different environments with same code we can use this //Name = "${terraform.workspace}-server"// FOR WORKSPACE CONCEPTS
}

# note ami must same region where ec2 launch we cannot take other regions where ec2 launch in one region and ami in other region got an error

ami = "ami-0bdd88bd06d16ba03"
instance_type = "t3.micro"
}

# VPC BLOCK

resource "aws_vpc" "one" {
tags = {
Name = "my-vpc" 
}
cidr_block = "10.0.0.0/16"
instance_tenancy = "default"
enable_dns_hostnames = true
}

# CREATION OF SUBNETS

resource "aws_subnet" "two" {
vpc_id = aws_vpc.one.id
tags = {
Name = "subnet-1"
}
availability_zone = "us-east-1a"
cidr_block = "10.0.1.0/24"
map_public_ip_on_launch = true
}

# CREATION OF 2 SUBNET

resource "aws_subnet" "three" {
vpc_id = aws_vpc.one.id
tags = {
Name = "subnet-2"
}
availability_zone = "us-east-1b"
cidr_block = "10.0.2.0/24"
map_public_ip_on_launch = true
}

#  CREATION OF INTERNET GATEWAY 

resource "aws_internet_gateway" "four" {
tags = {
Name = "my-igw"
}
vpc_id = aws_vpc.one.id  # HERE WE SHOULD GIVE VPC NAME AND LABEL NAME .id MUST IN THE END

}


# CREATION OF ROUTE TABLES 

resource "aws_route_table" "five" {    # FIVE IS A LABEL NAME WHERE WE CAN IDENTIFY EASILY
tags = {
Name = "my-rt"
}
vpc_id = aws_vpc.one.id   # VPC NAME WHAT WE CREATE BEFORE
route {
gateway_id = aws_internet_gateway.four.id   #ATTACH IGW GATWAY FOR ROUTE TABLE
cidr_block = "0.0.0.0/0"
}
}

# 2 IS FOR ANOTHER SUBNET FOR ROUTE ASSOCIATION

resource "aws_route_table_association" "six" {
subnet_id = aws_subnet.two.id
route_table_id = aws_route_table.five.id
}

resource "aws_route_table_association" "seven" {
subnet_id = aws_subnet.three.id
route_table_id = aws_route_table.five.id
}


# ATTACH LOAD BALANCERS

resource "aws_elb" "my-elb" {
name = "terraform-lb"
subnets = [aws_subnet.two.id, aws_subnet.three.id] # to attach subnets here
listener {
instance_port = 80 #where the application running on port we should give port number
instance_protocol = "http"
lb_port = 80
lb_protocol = "http"
}
}

# creation of security group 
resource "aws_security_group" "my-sg" {   
name = "chaithu-sg"  # ||  we can use for for different environments we need to 
#||change here name = "${terraform.workspace}-sg" 
description = " it is creted by terraform"

# inbound rules are called ingress and outbound are called egress#

ingress {
from_port = 22
to_port = 22
protocol = "tcp"
cidr_blocks = ["0.0.0.0/0"]
}

ingress {
from_port = 8080
to_port = 8080
protocol = "tcp"
cidr_blocks = ["0.0.0.0/0"]
}

ingress {
from_port = 8081
to_port = 8081
protocol = "tcp"
cidr_blocks = ["0.0.0.0/0"]
}

ingress {
from_port = 9000
to_port = 9000
protocol = "tcp"
cidr_blocks = ["0.0.0.0/0"]
}


egress {
from_port = 0
to_port = 0
protocol = "-1"
cidr_blocks = ["0.0.0.0/0"]
}
}
