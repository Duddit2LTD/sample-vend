
// We use azapi for container creation, as it does not require data plane access to the storage account.

data "azapi_resource_id" "account" {
  count     = var.paired_storage_account == false ? 1 : 0
  type      = "Microsoft.Storage/storageAccounts/blobServices@2021-06-22"
  name      = "default"
  parent_id = var.storage_account_id
}

resource "azapi_resource" "stocontainers" {
  type       = "Microsoft.Storage/storageAccounts/blobServices/containers@2022-09-01"
  count      = var.paired_storage_account == false ? 1 : 0
  name       = "containers"
  parent_id  = data.azapi_resource_id.account[0].resource_id
  body = jsonencode({
    properties = {
      immutableStorageWithVersioning = {
        enabled = false
      }
      metadata     = {}
      publicAccess = "None"
    }
  })
}

locals {
  module_dockers = { for file in fileset(path.module, "containers/**") : basename(dirname(file)) => dirname(file) if strcontains(lower(file), "dockerfile") }
  deploy_dockers = { for file in fileset(path.root, "containers/**") : basename(dirname(file)) => dirname(file) if strcontains(lower(file), "dockerfile") }
  all_dockers    = merge(local.module_dockers, local.deploy_dockers)
}

resource "null_resource" "tarballs" {
  for_each = var.paired_storage_account == false ? local.all_dockers : {}
  provisioner "local-exec" {
    working_dir = path.module
    command     = "tar -czvf ./containers/${each.key}.tar.gz -C ${each.value} ."
  }
}

// Now upload the tar ball files required to support any tooling deployment required by the platform, both mandatory module items, and externally supplied items.

resource "azurerm_storage_blob" "tarballs" {
  depends_on             = [azapi_resource.stocontainers, null_resource.tarballs]
  for_each               = var.paired_storage_account == false ? local.all_dockers : {}
  name                   = each.key
  storage_account_name   = var.storage_account_name
  storage_container_name = "containers"
  type                   = "Block"
  source                 = "${path.module}/containers/${each.key}.tar.gz"
  content_type           = "application/octet-stream"
  #content_md5            = filemd5("${path.module}/${each.key}.tar.gz")
}

resource "null_resource" "tarball_removal" {
  depends_on = [azurerm_storage_blob.tarballs]
  for_each   = var.paired_storage_account == false ? local.all_dockers : {}
  provisioner "local-exec" {
    working_dir = path.module
    command     = "rm ./containers/${each.key}.tar.gz"
  }
}
