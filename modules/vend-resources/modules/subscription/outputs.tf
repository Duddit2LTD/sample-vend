output "subscription_id" {
  value       = local.subscription_id
  description = <<DESCRIPTION
The subscription_id is the id of the newly created subscription, or that of the supplied var.subscription_id.
DESCRIPTION
}

output "subscription_resource_id" {
  value       = "/subscriptions/${local.subscription_id}"
  description = <<DESCRIPTION
The subscription_resource_id output is the Azure resource id for the newly created subscription.
DESCRIPTION
}

output "subscription_name" {
  value = local.subscription_display_name
  description = <<DESCRIPTION
The subscription_name output is the Azure display name for the newly created subscription.
DESCRIPTION
}
