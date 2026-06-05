provider "aws" {
   region = local.region 
#  region = "us-east-1" 
#  custom_ca_bundle = "/home/alikyi/certs/client.crt"
#  access_key = "ASIAU7WQGW5B45RBBXRB"
#  secret_key = "v7DuaHNB9aONiYTbr4X81v1dofaZDu5KsAGwU93O"


#  assume_role {
#    role_arn = "arn:aws:iam::342960289603:user/alikyi-cfg"
#    session_name = "terraform-session"
#  }

#  tls_config {
#  ca_certificate = file("/home/alikyi/CAcert.pem")
#  client_certificate = file("/home/alikyi/client.crt")
#  client_key = file("/home/alikyi/client.key")
#  }

}

provider "kubernetes" {
  host = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args = ["eks", "get-token", "--cluster-name", module.eks.cluster_name]
  }
}

provider "helm" {
  kubernetes {
    host = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args = ["eks", "get-token", "--cluster-name", module.eks.cluster_name]
     }
  }
}
