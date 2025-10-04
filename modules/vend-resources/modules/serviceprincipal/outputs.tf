output "principal_id" {
  value =  azuread_service_principal.tf_devops_principle_cicd_principal.id
}
output "client_id" {
  value = azuread_application.tf_devops_principal_cicd_app.client_id
}
output "object_id" {
  value = azuread_application.tf_devops_principal_cicd_app.object_id
}
output "client_secret" {
  value = azuread_service_principal_password.tf_devops_principle_cicd_principal_secret.value
  sensitive = true
}
