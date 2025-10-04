
// We use azapi for container creation, as it does not require data plane access to the storage account.

data "azapi_resource_id" "blobservice" {
  count     = var.paired_storage_account == false ? 1 : 0
  type      = "Microsoft.Storage/storageAccounts/blobServices@2021-06-22"
  name      = "default"
  parent_id = var.storage_account_id
}

resource "azapi_resource" "stocontainers" {
  type       = "Microsoft.Storage/storageAccounts/blobServices/containers@2022-09-01"
  for_each   = var.paired_storage_account == false ? toset(concat(var.blob_containers, [for x in fileset(path.module, "binaries/**") : split("/", x)[1] if strcontains(x, "dontcopy") == false], [for x in fileset(path.root, "binaries/**") : split("/", x)[1] if strcontains(x, "dontcopy") == false])) : toset([])
  name       = each.value
  parent_id  = data.azapi_resource_id.blobservice[0].resource_id
  body = jsonencode({
    properties = {
      immutableStorageWithVersioning = {
        enabled = false
      }
      metadata     = {}
      publicAccess = "None"
    }
  })
  lifecycle {
    ignore_changes = [ parent_id ]
  }
}

// Now upload the files required to support any tooling deployment required by the platform, both mandatory module items, and externally supplied items.

resource "azurerm_storage_blob" "module_blobs" {
  depends_on             = [azapi_resource.stocontainers]
  for_each               = var.paired_storage_account == false ? toset([for x in fileset(path.module, "binaries/**") : x if strcontains(x, "dontcopy") == false && contains(toset([for x in fileset(path.root, "binaries/**") : x if strcontains(x, "dontcopy") == false]), x) == false]) : toset([])
  name                   = replace(each.value, "binaries/", "")
  storage_account_name   = var.storage_account_name
  storage_container_name = split("/", each.value)[1]
  type                   = "Block"
  source                 = "${path.module}/${each.value}"
  content_type           = "application/octet-stream"
  content_md5            = filemd5("${path.module}/${each.value}")
}

resource "azurerm_storage_blob" "deployment_blobs" {
  depends_on             = [azapi_resource.stocontainers]
  for_each               = var.paired_storage_account == false ? toset([for x in fileset(path.root, "binaries/**") : x if strcontains(x, "dontcopy") == false]) : toset([])
  name                   = replace(each.value, "binaries/", "")
  storage_account_name   = var.storage_account_name
  storage_container_name = split("/", each.value)[1]
  type                   = "Block"
  source                 = "${path.root}/${each.value}"
  content_type           = "application/octet-stream"
  content_md5            = filemd5("${path.root}/${each.value}")
}
