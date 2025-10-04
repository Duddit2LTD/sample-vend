output "name" {
    value = var.repo_name
}

output "id" {
   value = azuredevops_git_repository.tf_repo.id
}
