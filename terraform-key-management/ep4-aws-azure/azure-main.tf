# 4편: Azure Managed Identity + Key Vault (시크릿을 코드에 두지 않기)
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "mytfstate"
    container_name       = "tfstate"
    key                  = "prod.terraform.tfstate"
    use_azuread_auth     = true # 스토리지 키 대신 Entra ID
  }
}

provider "azurerm" {
  features {}
  use_msi = true # 실행 환경의 Managed Identity 사용
}

data "azurerm_key_vault_secret" "db_password" {
  name         = "db-password"
  key_vault_id = "/subscriptions/.../vaults/my-keyvault"
}
