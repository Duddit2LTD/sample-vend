resource "azurerm_user_assigned_identity" "umi" {
  location            = var.location
  name                = join("-", compact([var.name_prefix, var.name,"umi"]))
  resource_group_name = var.resource_group_name
}

resource "azuread_group_member" "tf_group_pdns_member" {
  count = var.pdns_contributor_group !="" ? 1 : 0
  group_object_id  = var.pdns_contributor_group
  member_object_id = azurerm_user_assigned_identity.umi.principal_id
}