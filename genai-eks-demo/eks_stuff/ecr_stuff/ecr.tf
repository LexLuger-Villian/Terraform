provider "aws" {
   #region = local.region
    region = data.terraform_remote_state.network.outputs.region_output
#   region = "us-east-1"
}

#data "aws_region" "current" {}

data "terraform_remote_state" "network" {
  backend = "local"

  config = {
    path = "../terraform.tfstate"
  }
}

data "aws_region" "current" {}

resource "aws_ecr_repository" "my-llama" {
  name = "my-llama"
  image_tag_mutability = "MUTABLE"
}
output "ecr_push_cmds" {
  description = "Command to authenticate with ECR and push the container image."
  value = <<EOT
  aws ecr get-login-password --region ${data.terraform_remote_state.network.outputs.region_output} | docker login --username AWS --password-stdin ${aws_ecr_repository.my-llama.repository_url}

  docker tag my-llama ${aws_ecr_repository.my-llama.repository_url}
  docker push ${aws_ecr_repository.my-llama.repository_url}
  EOT
}
