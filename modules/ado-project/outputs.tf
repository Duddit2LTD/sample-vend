output "name" {
    value = azuredevops_project.ado_project.name 
}

output "id" {
    value = azuredevops_project.ado_project.id
}

#output "build_accounts" {
#    value = data.azuredevops_users.build_service_account.users
#    #value = [for x in data.azuredevops_users.build_service_account.users : x if x.display_name == "${var.ado_project_name} Build Service (${split("/", data.azuredevops_client_config.ado_client.organization_url)[length(split("/", data.azuredevops_client_config.ado_client.organization_url)) - 1]})"][0].descriptor
#}