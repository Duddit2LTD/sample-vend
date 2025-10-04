// Not actually needed or used 
/*
output "role_assignment_id" {
  description = "The Azure resource id of the created role assignment."
  value       = var.role_assignment_principal_id == "serviceprinciple" ? azurerm_role_assignment.this.id
}

output "role_assignment_name" {
  description = "The Azure name (uuid) of the created role assignment."
  value       = var.role_assignment_principal_id == "serviceprinciple" ? azurerm_role_assignment.this.name
}
*/