data "terraform_remote_state" "base" {
  count   = var.no_resources ? 0 : 1
  backend = "azurerm"
  config = {
    use_azuread_auth     = true
    storage_account_name = "${cicd_storage_account}"
    container_name       = var.workload_name
    key                  = "base.terraform.tfstate"
  }
}

 