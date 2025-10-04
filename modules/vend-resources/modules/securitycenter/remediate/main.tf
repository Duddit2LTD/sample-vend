resource "azurerm_subscription_policy_remediation" "monitor_auto_provisioning_remediation" {
  name                           = "${var.name}-remediation"
  subscription_id                = var.subscription_id
  policy_assignment_id           = var.initiative_id
  policy_definition_reference_id = var.policy_reference_id
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [subscription_id]
  }
}
