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

module "resource_group" {
  source = "git::https://github.com/Think-Cube/terraform-azurerm-resource-group.git?ref=v1.0.1"

  name     = "rg-identity-weu"
  location = var.location
}

module "identity" {
  # Outside this repository:
  # source = "git::https://github.com/Think-Cube/terraform-azurerm-user-assigned-identity.git?ref=v1.0.0"
  source = "../.."

  name                = "id-app-weu"
  resource_group_name = module.resource_group.name
  location            = var.location
}
