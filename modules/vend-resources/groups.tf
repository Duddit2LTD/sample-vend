data "azuread_client_config" "current" {}

resource "azuread_group" "tf_group_netops" {
  count            = var.BOOTSTRAP == false && var.role_assignment_enabled && var.paired_is_same_id == false ? 1 : 0
  display_name     = "Network Operations (${local.subscription_name})"
  mail_enabled     = false
  security_enabled = true
  assignable_to_role = false
  owners = concat([data.azuread_client_config.current.object_id],var.admin_owners)
  # wait 60s for server replication before permitting later operations
  provisioner "local-exec" {
    command = "sleep 90"
  }  
}

resource "azuread_group" "tf_group_secops" {
  count            = var.BOOTSTRAP == false && var.role_assignment_enabled && var.paired_is_same_id == false ? 1 : 0
  display_name     = "Security Operations (${local.subscription_name})"
  mail_enabled     = false
  security_enabled = true
  assignable_to_role = false
  owners = concat([data.azuread_client_config.current.object_id],var.admin_owners)
  # wait 60s for server replication before permitting later operations
  provisioner "local-exec" {
    command = "sleep 90"
  }   
}

resource "azuread_group" "tf_group_owners" {
  count            = var.BOOTSTRAP == false && var.role_assignment_enabled && var.paired_is_same_id == false ? 1 : 0
  display_name     = "Subscription Owners (${local.subscription_name})"
  mail_enabled     = false
  security_enabled = true
  assignable_to_role = false
  owners =  concat([data.azuread_client_config.current.object_id],var.subscription_owners)
  # wait 60s for server replication before permitting later operations
  provisioner "local-exec" {
    command = "sleep 90"
  }   
}

resource "azuread_group" "tf_group_appsupport" {
  count            = var.BOOTSTRAP == false && var.role_assignment_enabled && var.paired_is_same_id == false ? 1 : 0
  display_name     = "AppSupport (${local.subscription_name})"
  mail_enabled     = false
  security_enabled = true
  assignable_to_role = false
  owners = concat([data.azuread_client_config.current.object_id],var.subscription_owners)
  # wait 60s for server replication before permitting later operations
  provisioner "local-exec" {
    command = "sleep 90"
  }   
}

# Default Group Members

resource "azuread_group_member" "tf_group_owners_members" {
  for_each = var.BOOTSTRAP == false && var.role_assignment_enabled && var.paired_is_same_id == false ? toset(concat(var.subscription_owners,var.admin_owners)) : toset([])
  group_object_id  = azuread_group.tf_group_owners[0].id
  member_object_id = each.value
}

resource "azuread_group_member" "tf_group_netops_members" {
  for_each = var.BOOTSTRAP == false && var.role_assignment_enabled && var.paired_is_same_id == false ? toset(var.admin_owners) : toset([])
  group_object_id  = azuread_group.tf_group_netops[0].id
  member_object_id = each.value
}

resource "azuread_group_member" "tf_group_secops_members" {
  for_each = var.BOOTSTRAP == false && var.role_assignment_enabled && var.paired_is_same_id == false ? toset(var.admin_owners) : toset([])
  group_object_id  = azuread_group.tf_group_secops[0].id
  member_object_id = each.value
}

resource "azuread_group_member" "tf_group_appsupport_members" {
  for_each = var.BOOTSTRAP == false && var.role_assignment_enabled && var.paired_is_same_id == false ? toset(concat(var.subscription_owners,var.admin_owners)) : toset([])
  group_object_id  = azuread_group.tf_group_appsupport[0].id
  member_object_id = each.value
}

