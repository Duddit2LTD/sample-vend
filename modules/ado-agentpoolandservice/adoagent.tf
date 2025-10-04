resource "time_sleep" "wait_for_ado" {
  depends_on      = [ azurerm_federated_identity_credential.vend_fedaccess_cred, azuredevops_serviceendpoint_azurerm.vend_fedaccess_endpoint ]
  triggers = {
    issuer = azurerm_federated_identity_credential.vend_fedaccess_cred.issuer
    id = azuredevops_serviceendpoint_azurerm.vend_fedaccess_endpoint.id
    vmss = var.vmss_id 
  }
  create_duration = "2m"
}

resource "terraform_data" "vmss_id" {
  input = var.vmss_id 
}

resource "terraform_data" "name" {
  input = trim("${local.ado_project_name}-${var.workload_name}-${var.environment_name==var.workload_name ? "" : var.environment_name}", "-")
}

resource "azuredevops_elastic_pool" "runner_pool" {
  depends_on = [ time_sleep.wait_for_ado ]
  count                  = var.setup_pool ? 1 : 0
  name                   = terraform_data.name.output
  service_endpoint_id    = azuredevops_serviceendpoint_azurerm.vend_fedaccess_endpoint.id
  service_endpoint_scope = var.ado_project_id

  desired_idle           = var.min_agents
  max_capacity           = var.max_agents
  time_to_live_minutes   = var.timeout_agents
  recycle_after_each_use = var.recycle_agents
  agent_interactive_ui   = false
  auto_provision         = false
  auto_update            = true
  azure_resource_id      = var.vmss_id
  lifecycle {
    create_before_destroy = false
    replace_triggered_by = [ terraform_data.vmss_id, terraform_data.name ]
  }
}

resource "azuredevops_agent_queue" "runner_pool" {
  count         = var.setup_pool ? 1 : 0
  project_id    = var.ado_project_id
  agent_pool_id = azuredevops_elastic_pool.runner_pool[0].id
  lifecycle {
    ignore_changes = [ agent_pool_id ]
  }
}

