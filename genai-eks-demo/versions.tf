terraform {
  required_version = ">= 1.5.7"
  required_providers {
    aws = {
      source = "hashicorp/aws"
      #version = "< 6.0.0"
      #version = ">= 5.96"
      version = "<= 6.28.0"
      #version = "<= 6.39.0"
    }
    helm = {
      source = "hashicorp/helm"
      #version = ">= 2.17"
      version = "< 3.0"
    }
    kubernetes = {
      source = "hashicorp/kubernetes"
      version = ">= 2.36"
    }
  }
}
