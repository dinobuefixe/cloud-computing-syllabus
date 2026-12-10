# Session 08 tutorial: a 1-node minikube cluster created by Terraform.
#   terraform init
#   terraform plan
#   terraform apply
#   terraform destroy

terraform {
  required_version = "~> 1.17.0"

  required_providers {
    minikube = {
      source  = "scott-the-programmer/minikube"
      version = "~> 0.8.0"
    }
  }
}

provider "minikube" {
  kubernetes_version = "v1.37.2"
}

resource "minikube_cluster" "tutorial" {
  cluster_name = "tutorial08"
  driver       = "docker"
  nodes        = 1
  cpus         = "2"
  memory       = "2048mb"
}

output "host" {
  description = "Address of the cluster API server."
  value       = minikube_cluster.tutorial.host
}
