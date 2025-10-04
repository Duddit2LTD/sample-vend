data "azurerm_client_config" "current" {}

resource "azuredevops_serviceendpoint_azurerm" "vend_fedaccess_endpoint" {
  project_id                             = var.ado_project_id
  service_endpoint_name                  = trim(substr("${terraform_data.name.output}",0,120),"-")
  description                            = "Service connection for ${local.ado_project_name}-${var.subscription_name}-${var.workload_name}-${var.environment_name} managed by Terraform"
  service_endpoint_authentication_scheme = "WorkloadIdentityFederation"
  credentials {
    serviceprincipalid = var.client_id
  }
  azurerm_spn_tenantid      = data.azurerm_client_config.current.tenant_id
  azurerm_subscription_id   = var.subscription_id
  azurerm_subscription_name = var.subscription_name
}

resource "azurerm_federated_identity_credential" "vend_fedaccess_cred" {
  name                = trim(substr("ado-${terraform_data.name.output}",0,120),"-")
  resource_group_name = var.resource_group
  parent_id           = var.umi_id
  audience            = ["api://AzureADTokenExchange"]
  issuer              = azuredevops_serviceendpoint_azurerm.vend_fedaccess_endpoint.workload_identity_federation_issuer
  subject             = azuredevops_serviceendpoint_azurerm.vend_fedaccess_endpoint.workload_identity_federation_subject
}

