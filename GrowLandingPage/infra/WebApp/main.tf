terraform {
  required_version = ">=1.12"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">=5.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "stgrg"
    storage_account_name = "stgrgvs"
    container_name       = "devtfstate"
    key                  = "dev.terraform.tfstate"
    use_azuread_auth     = true
  }
}

provider "azurerm" {
  features {}
}


