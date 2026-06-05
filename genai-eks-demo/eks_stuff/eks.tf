data "aws_region" "current" {}

provider "aws" {
   #region = local.region
    region = data.terraform_remote_state.network.outputs.aws_region
#   region = "us-east-1"
}


data "terraform_remote_state" "network" {
  backend = "local"

  config = {
    path = "../terraform.tfstate"
  }
}

#resource "aws_eks_addon" "example" {
  #cluster_name = aws_eks_cluster.example.name
#  cluster_name = data.terraform_remote_state.network.outputs.name_output
#  addon_name = "vpc-cni"
#}


module "eks" {
  source = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"
  #name = local.name
  
  addons = {
    coredns                = {
      configuration_values = jsonencode({
        tolerations = [
          # Allow CoreDNS to run on the same nodes as the Karpenter controller
          # for use during cluster creation when Karpenter nodes do not yet exist
          {
            key    = "karpenter.sh/controller"
            value  = "true"
            effect = "NoSchedule"
          }
        ]
      })
    }

    eks-pod-identity-agent = {
      before_compute = true
    }
    kube-proxy             = {}
    vpc-cni                = {
      before_compute = true
    }
  }




  name = data.terraform_remote_state.network.outputs.name_output
  #kubernetes_version = "1.33"
  kubernetes_version = "1.35"
  enable_cluster_creator_admin_permissions = true
  endpoint_public_access = true
  #vpc_id = module.vpc.vpc_id
  vpc_id = data.terraform_remote_state.network.outputs.vpc_id
  #subnet_ids = module.vpc.private_subnets
  subnet_ids = data.terraform_remote_state.network.outputs.private_subnets_output

  eks_managed_node_groups = {
    eks-mng = {
      #instance_types = ["m5.large", "m6i.large","m6a.large","m7i.large","m7a.large"]
      #ami_type       = "AL2023_x86_64_STANDARD"  
      instance_types = ["m7i-flex.large"]
      #instance_types = ["m5.large"]
      capacity_type = "ON_DEMAND"
      max_size = 3
      desired_size = 2
      use_custom_launch_template = false
      disk_size = 50
/*
      labels = {
        # Used to ensure Karpenter runs on nodes that it does not manage
        "karpenter.sh/controller" = "true"
      }
      taints = {
        # The pods that do not tolerate this taint should run on nodes
        # created by Karpenter
        karpenter = {
          key    = "karpenter.sh/controller"
          value  = "true"
          effect = "NO_SCHEDULE"
        }
      }
*/

    }
  
    karpenter = {
      #instance_types = ["m5.large", "m6i.large","m6a.large","m7i.large","m7a.large"]
      ami_type       = "AL2023_x86_64_STANDARD"
      #ami_type       = "BOTTLEROCKET_x86_64"
      instance_types = ["m7i-flex.large"]
      #instance_types = ["m5.large"]
      capacity_type = "ON_DEMAND"
      max_size = 3
      desired_size = 1
      labels = {
        # Used to ensure Karpenter runs on nodes that it does not manage
        "karpenter.sh/controller" = "true"
      }
      taints = {
        # The pods that do not tolerate this taint should run on nodes
        # created by Karpenter
        karpenter = {
          key    = "karpenter.sh/controller"
          value  = "true"
          effect = "NO_SCHEDULE"
        }
      }
    }
  }

  
  node_security_group_tags = { "karpenter.sh/discovery" = data.terraform_remote_state.network.outputs.name_output }
}


output "cluster_endpoint" {
    description = "CLUSTER_ENDPOINT"
    value = module.eks.cluster_endpoint
}

output "region_output" {
    description = "REGION"
    value = data.aws_region.current.region
    #value = local.region
}

output "oidc_provider_arn_output" {
    description = "OIDC_PROVIDER_ARN"
    value = module.eks.oidc_provider_arn 
    #value = local.region
}

output "cluster_version_output" {
    description = "CLUSTER_VERSION"
    value = module.eks.cluster_version 
    #value = local.region
}

output "cluster_name_output" {
    description = "CLUSTER_NAME"
    value = data.terraform_remote_state.network.outputs.name_output
    #value = local.region
}

output "configure_kubectl" {
    description = "Configure kubectl"
    value = "aws eks --region ${data.aws_region.current.region} update-kubeconfig --name ${module.eks.cluster_name}"
    #value = "aws eks --region ${data.terraform_remote_state.network.outputs.aws_region} update-kubeconfig --name ${module.eks.cluster_name}"
}
