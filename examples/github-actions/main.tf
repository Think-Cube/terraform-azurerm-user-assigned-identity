terraform {
  required_version = ">= 1.14"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# An identity that deployments from the production environment of a GitHub
# repository sign in as, without secrets, and that may manage one resource group.
module "identity" {
  # Outside this repository:
  # source = "git::https://github.com/Think-Cube/terraform-azurerm-user-assigned-identity.git?ref=v1.0.0"
  source = "../.."

  name                = "id-github-${var.repository_name}-prod"
  resource_group_name = module.identity_resource_group.name
  location            = var.location

  federated_identity_credentials = {
    github-production = {
      issuer  = "https://token.actions.githubusercontent.com"
      subject = "repo:${var.repository_owner}/${var.repository_name}:environment:production"
    }
  }
}

module "identity_resource_group" {
  source = "git::https://github.com/Think-Cube/terraform-azurerm-resource-group.git?ref=v1.0.1"

  name     = "rg-identities-weu"
  location = var.location
}

module "app_resource_group" {
  source = "git::https://github.com/Think-Cube/terraform-azurerm-resource-group.git?ref=v1.0.1"

  name     = "rg-${var.repository_name}-prod-weu"
  location = var.location

  role_assignments = {
    github_deployments = {
      role_definition_id_or_name = "Contributor"
      principal_id               = module.identity.principal_id
      principal_type             = "ServicePrincipal"
    }
  }
}
