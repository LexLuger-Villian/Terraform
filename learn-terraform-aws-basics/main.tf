provider "aws" {
  region = "us-east-2"
}

data "aws_ami" "rhel10" {
  most_recent = true

  filter {
    name = "name"
    values = ["RHEL_HA-10.0.0_HVM-20250918-x86_64-0-Hourly2-GP3"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }


  owners = ["309956199498"]
}

resource "aws_instance" "app_server" {
  ami = data.aws_ami.rhel10.id
  instance_type = "t3.micro"

  tags = {
    Name = "learn-terraform"
  }
}
