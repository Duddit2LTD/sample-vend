output "fedaccess_id" {
  value = try(azuredevops_serviceendpoint_azurerm.vend_fedaccess_endpoint.id, null)
}

output "queue_id" {
  value = try(azuredevops_agent_queue.runner_pool[0].id, null)
}

output "pool_name" {
  value = try(azuredevops_elastic_pool.runner_pool[0].name, null)
}

output "service_connection_name" {
  value = azuredevops_serviceendpoint_azurerm.vend_fedaccess_endpoint.service_endpoint_name
}

output "service_connection_id" {
  value = azuredevops_serviceendpoint_azurerm.vend_fedaccess_endpoint.id
}
