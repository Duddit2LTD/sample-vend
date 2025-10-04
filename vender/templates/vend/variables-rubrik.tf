# We read the security for Rubrik FROM the keyv secret

data "azurerm_key_vault_secret" "rubrik" {
  count        = 1
  name         = "Rubrik-svc"
  key_vault_id = "/subscriptions/3deaf0ca-5049-4244-9c36-d0ed6ce50924/resourceGroups/fbd-p-eun-cicd-core-rg/providers/Microsoft.KeyVault/vaults/eun-cicd-kv-ntpe"
}