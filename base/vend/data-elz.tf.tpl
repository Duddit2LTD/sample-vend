data "terraform_remote_state" "cicd" {
  backend = "azurerm"
  config = {
    use_azuread_auth     = true
    storage_account_name = "${cicd_storage_account}"
    container_name       = "${cicd_container}"
    key                  = "${cicd_state}.terraform.tstate""
  }
}
