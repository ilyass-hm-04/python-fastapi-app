terraform {
  required_version = ">= 1.9.0"

  # State persistant : stocké dans un Secret "tfstate-default-fastapi-state" du namespace
  # (le namespace est fourni par la variable d'environnement KUBE_NAMESPACE)
  backend "kubernetes" {
    secret_suffix = "fastapi-state"
    config_path   = "~/.kube/config"
  }

  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.33"
    }
  }
}

# Pas de config_context codé en dur : on utilise le contexte courant du kubeconfig
provider "kubernetes" {
  config_path = "~/.kube/config"
}

variable "namespace_name" {
  description = "Existing OpenShift Developer Sandbox namespace (fourni via TF_VAR_namespace_name)"
  type        = string
}

resource "kubernetes_config_map" "app_config" {
  metadata {
    name      = "fastapi-config"
    namespace = var.namespace_name
  }

  data = {
    APP_NAME    = "fastapi-starter"
    ENVIRONMENT = "production"
  }
}
