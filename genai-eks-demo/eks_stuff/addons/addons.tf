

data "terraform_remote_state" "eks" {
  backend = "local"

  config = {
    path = "../terraform.tfstate"
  }
}

provider "aws" {
   #region = local.region
    region = data.terraform_remote_state.eks.outputs.region_output
#   region = "us-east-1"
}

provider "kubernetes" {
  config_path = "~/.kube/config"
#host = module.eks.cluster_endpoint
host = data.terraform_remote_state.eks.outputs.cluster_endpoint
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", data.terraform_remote_state.eks.outputs.cluster_name_output]
    #args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name]
  }
}


module "eks_blueprints_addons" {
    source = "aws-ia/eks-blueprints-addons/aws"
    version = "~> 1.23"
#   cluster_name = module.eks.cluster_name
#   cluster_endpoint = module.eks.cluster_endpoint
#   cluster_version = module.eks.cluster_version
#   oidc_provider_arn = module.eks.oidc_provider_arn

    cluster_name = data.terraform_remote_state.eks.outputs.cluster_name_output
    cluster_endpoint = data.terraform_remote_state.eks.outputs.cluster_endpoint
    cluster_version = data.terraform_remote_state.eks.outputs.cluster_version_output
    oidc_provider_arn = data.terraform_remote_state.eks.outputs.oidc_provider_arn_output
    enable_aws_load_balancer_controller = true
#    enable_metrics_server = true

/*
#  eks_addons = {
#    coredns = {}
#    kube-proxy = {}
#    vpc-cni = {}
#    eks-pod-identity-agent = {}
#  }
*/

}

module "karpenter" {
  source = "terraform-aws-modules/eks/aws//modules/karpenter"
  version = "> 21.00"

  #cluster_name = module.eks.cluster_name
  cluster_name = data.terraform_remote_state.eks.outputs.cluster_name_output
  #enable_v1_permissions = true
  namespace = "kube-system"

  node_iam_role_use_name_prefix = false
  #node_iam_role_name = local.name
  node_iam_role_name = data.terraform_remote_state.eks.outputs.cluster_name_output 
  create_pod_identity_association = true
}



provider "aws" {
  region = "us-east-1"
  alias = "virginia"
}

data "aws_ecrpublic_authorization_token" "token" {
  provider = aws.virginia
}


resource "helm_release" "karpenter" {
  name			= "karpenter"
  namespace		= "kube-system"
  repository		= "oci://public.ecr.aws/karpenter"
  repository_username	= data.aws_ecrpublic_authorization_token.token.user_name
  repository_password	= data.aws_ecrpublic_authorization_token.token.password
  chart			= "karpenter"
  #version		= "> 1.4.0"
  #version		= "> 1.12.1"
  timeout = "600" # Increase timeout from default 5m to 10m
  values = [
    #clusterName: ${module.eks.cluster_name}
    #clusterEndpoint: ${module.eks.cluster_endpoint}
  <<-EOT
  dnsPolicy: Default
  settings:
    clusterName: ${data.terraform_remote_state.eks.outputs.cluster_name_output}
    clusterEndpoint: ${data.terraform_remote_state.eks.outputs.cluster_endpoint}
    interruptionQueue: ${module.karpenter.queue_name}
  webhook:
    enabled:false
  EOT
  ]

  lifecycle {
    ignore_changes = [
      repository_password
    ]
  }
}


output "region_output" {
    description = "REGION"
    value = data.terraform_remote_state.eks.outputs.region_output
    #value = local.region
}
