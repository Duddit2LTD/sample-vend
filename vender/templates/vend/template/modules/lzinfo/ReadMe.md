## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_azapi"></a> [azapi](#requirement\_azapi) | 1.13.1 |
| <a name="requirement_azuread"></a> [azuread](#requirement\_azuread) | ~>2.49.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~>3.117.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | 3.6.1 |
| <a name="requirement_tls"></a> [tls](#requirement\_tls) | 4.0.5 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~>3.117.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_region"></a> [region](#module\_region) | claranet/regions/azurerm | 6.1.0 |

## Resources

| Name | Type |
|------|------|
| [azurerm_disk_encryption_set.des](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/disk_encryption_set) | data source |
| [azurerm_key_vault.keyvault](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault) | data source |
| [azurerm_key_vault_secret.joinpwd](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault_secret) | data source |
| [azurerm_key_vault_secret.joinusr](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault_secret) | data source |
| [azurerm_key_vault_secret.lawkey](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault_secret) | data source |
| [azurerm_network_security_group.nsg](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/network_security_group) | data source |
| [azurerm_resources.des](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.keyvaults](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.networks](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.nsgs](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.routetables](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.storageaccounts](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_route_table.routetable](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/route_table) | data source |
| [azurerm_storage_account.cicdstorage](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/storage_account) | data source |
| [azurerm_subnet.subnets](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/subnet) | data source |
| [azurerm_virtual_network.vnet](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/virtual_network) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_location"></a> [location](#input\_location) | The location to deploy this netapp into | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_adjoinpwd"></a> [adjoinpwd](#output\_adjoinpwd) | The AD join password secret |
| <a name="output_adjoinuser"></a> [adjoinuser](#output\_adjoinuser) | The AD join username secret |
| <a name="output_cicdstorage"></a> [cicdstorage](#output\_cicdstorage) | The cicd storage account for this region (used for scripts and storage) |
| <a name="output_des"></a> [des](#output\_des) | The disk encryption set to use for this region |
| <a name="output_keyvault"></a> [keyvault](#output\_keyvault) | The primary cicd keyvault in this region |
| <a name="output_log_analytics_key"></a> [log\_analytics\_key](#output\_log\_analytics\_key) | The LAW key to leverage in this region |
| <a name="output_nsg"></a> [nsg](#output\_nsg) | The primary nsg for the virtual network in this region |
| <a name="output_nva"></a> [nva](#output\_nva) | The IP of the central nva in this region |
| <a name="output_route"></a> [route](#output\_route) | The default routing table for the virtual network in this region |
| <a name="output_subnets"></a> [subnets](#output\_subnets) | The subnets presently created within the vnet in this region |
| <a name="output_vnet"></a> [vnet](#output\_vnet) | The virtual network resource for the landing zone in this region |
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_azapi"></a> [azapi](#requirement\_azapi) | 1.13.1 |
| <a name="requirement_azuread"></a> [azuread](#requirement\_azuread) | ~>2.49.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~>3.117.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | 3.6.1 |
| <a name="requirement_tls"></a> [tls](#requirement\_tls) | 4.0.5 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_azapi"></a> [azapi](#provider\_azapi) | 1.13.1 |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~>3.117.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_region"></a> [region](#module\_region) | claranet/regions/azurerm | 6.1.0 |

## Resources

| Name | Type |
|------|------|
| [azapi_resource_list.dnszones](https://registry.terraform.io/providers/Azure/azapi/1.13.1/docs/data-sources/resource_list) | data source |
| [azurerm_disk_encryption_set.des](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/disk_encryption_set) | data source |
| [azurerm_key_vault.keyvault](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault) | data source |
| [azurerm_key_vault_secret.joinpwd](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault_secret) | data source |
| [azurerm_key_vault_secret.joinusr](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault_secret) | data source |
| [azurerm_key_vault_secret.lawkey](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault_secret) | data source |
| [azurerm_location.region](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/location) | data source |
| [azurerm_network_security_group.nsg](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/network_security_group) | data source |
| [azurerm_resources.des](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.keyvaults](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.networks](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.nsgs](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.routetables](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.storageaccounts](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_route_table.routetable](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/route_table) | data source |
| [azurerm_storage_account.cicdstorage_local](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/storage_account) | data source |
| [azurerm_storage_account.cicdstorage_remote](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/storage_account) | data source |
| [azurerm_subnet.subnets](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/subnet) | data source |
| [azurerm_virtual_network.vnet](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/virtual_network) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_location"></a> [location](#input\_location) | The location to deploy this netapp into | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_adjoinpwd"></a> [adjoinpwd](#output\_adjoinpwd) | The AD join password secret |
| <a name="output_adjoinuser"></a> [adjoinuser](#output\_adjoinuser) | The AD join username secret |
| <a name="output_cicdstorage"></a> [cicdstorage](#output\_cicdstorage) | The cicd storage account for this region pair (used for scripts and storage) |
| <a name="output_cmk_keyname"></a> [cmk\_keyname](#output\_cmk\_keyname) | The default key name for customer managed keys for storage accounts |
| <a name="output_des"></a> [des](#output\_des) | The disk encryption set to use for this region |
| <a name="output_dnszones"></a> [dnszones](#output\_dnszones) | The global private DNS zones list |
| <a name="output_keyvault"></a> [keyvault](#output\_keyvault) | The primary cicd keyvault in this region |
| <a name="output_log_analytics_key"></a> [log\_analytics\_key](#output\_log\_analytics\_key) | The LAW key to leverage in this region |
| <a name="output_nsg"></a> [nsg](#output\_nsg) | The primary nsg for the virtual network in this region |
| <a name="output_nva"></a> [nva](#output\_nva) | The IP of the central nva in this region |
| <a name="output_route"></a> [route](#output\_route) | The default routing table for the virtual network in this region |
| <a name="output_subnets"></a> [subnets](#output\_subnets) | The subnets presently created within the vnet in this region |
| <a name="output_vnet"></a> [vnet](#output\_vnet) | The virtual network resource for the landing zone in this region |
| <a name="output_zone_mappings"></a> [zone\_mappings](#output\_zone\_mappings) | The zone mappings for this azure region |
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_azapi"></a> [azapi](#requirement\_azapi) | 1.13.1 |
| <a name="requirement_azuread"></a> [azuread](#requirement\_azuread) | ~>2.49.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~>3.117.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | 3.6.1 |
| <a name="requirement_tls"></a> [tls](#requirement\_tls) | 4.0.5 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_azapi"></a> [azapi](#provider\_azapi) | 1.13.1 |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~>3.117.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_region"></a> [region](#module\_region) | claranet/regions/azurerm | 6.1.0 |

## Resources

| Name | Type |
|------|------|
| [azapi_resource_list.dnszones](https://registry.terraform.io/providers/Azure/azapi/1.13.1/docs/data-sources/resource_list) | data source |
| [azurerm_disk_encryption_set.des](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/disk_encryption_set) | data source |
| [azurerm_key_vault.keyvault](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault) | data source |
| [azurerm_key_vault_secret.joinpwd](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault_secret) | data source |
| [azurerm_key_vault_secret.joinusr](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault_secret) | data source |
| [azurerm_key_vault_secret.lawid](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault_secret) | data source |
| [azurerm_key_vault_secret.lawkey](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault_secret) | data source |
| [azurerm_key_vault_secret.lawname](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault_secret) | data source |
| [azurerm_location.region](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/location) | data source |
| [azurerm_network_security_group.nsg](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/network_security_group) | data source |
| [azurerm_resources.des](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.keyvaults](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.networks](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.nsgs](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.routetables](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.storageaccounts](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_route_table.routetable](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/route_table) | data source |
| [azurerm_storage_account.cicdstorage_local](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/storage_account) | data source |
| [azurerm_storage_account.cicdstorage_remote](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/storage_account) | data source |
| [azurerm_subnet.subnets](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/subnet) | data source |
| [azurerm_virtual_network.vnet](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/virtual_network) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_location"></a> [location](#input\_location) | The location to deploy this netapp into | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_adjoinpwd"></a> [adjoinpwd](#output\_adjoinpwd) | The AD join password secret |
| <a name="output_adjoinuser"></a> [adjoinuser](#output\_adjoinuser) | The AD join username secret |
| <a name="output_cicdstorage"></a> [cicdstorage](#output\_cicdstorage) | The cicd storage account for this region pair (used for scripts and storage) |
| <a name="output_cmk_keyname"></a> [cmk\_keyname](#output\_cmk\_keyname) | The default key name for customer managed keys for storage accounts |
| <a name="output_des"></a> [des](#output\_des) | The disk encryption set to use for this region |
| <a name="output_dnszones"></a> [dnszones](#output\_dnszones) | The global private DNS zones list |
| <a name="output_keyvault"></a> [keyvault](#output\_keyvault) | The primary cicd keyvault in this region |
| <a name="output_log_analytics_wsid"></a> [log\_analytics\_wsid](#output\_log\_analytics\_wsid) | The LAW id to leverage in this region |
| <a name="output_log_analytics_wskey"></a> [log\_analytics\_wskey](#output\_log\_analytics\_wskey) | The LAW key to leverage in this region |
| <a name="output_log_analytics_wsname"></a> [log\_analytics\_wsname](#output\_log\_analytics\_wsname) | The LAW name to leverage in this region |
| <a name="output_nsg"></a> [nsg](#output\_nsg) | The primary nsg for the virtual network in this region |
| <a name="output_nva"></a> [nva](#output\_nva) | The IP of the central nva in this region |
| <a name="output_route"></a> [route](#output\_route) | The default routing table for the virtual network in this region |
| <a name="output_subnets"></a> [subnets](#output\_subnets) | The subnets presently created within the vnet in this region |
| <a name="output_vnet"></a> [vnet](#output\_vnet) | The virtual network resource for the landing zone in this region |
| <a name="output_zone_mappings"></a> [zone\_mappings](#output\_zone\_mappings) | The zone mappings for this azure region |
