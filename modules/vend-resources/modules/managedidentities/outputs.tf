output "name" {
  value = var.name 
}

output "principal" {
  value = azurerm_user_assigned_identity.umi.principal_id 
}

output "id" {
  value = azurerm_user_assigned_identity.umi.id
}
