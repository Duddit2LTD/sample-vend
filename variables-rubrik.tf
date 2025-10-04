# We read the security for Rubrik FROM the keyv secret, when it exists.

# For a full rebuild, you'll bootstrap, but will need to add this secret in to allow completion of bootstrap.

data "azurerm_key_vault_secret" "rubrik" {
  count        = 1
  name         = "Rubrik-svc"
  key_vault_id = module.subscription_resources[0].keyvault_id
}