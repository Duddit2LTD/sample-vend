# Subnet Module

This module provides subnetting capabilities within FBD landing zones, that support the required NVA routing design, and permit multi-tiered applications within that regime to facilitate the potential migration to micro-segmentation in future.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~>3.94.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~>3.94.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_region"></a> [region](#module\_region) | claranet/regions/azurerm | 6.1.0 |

## Resources

| Name | Type |
|------|------|
| [azurerm_network_security_rule.testing_nsg_rule_block_in](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule) | resource |
| [azurerm_network_security_rule.testing_nsg_rule_block_out](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule) | resource |
| [azurerm_network_security_rule.testing_nsg_rules_in](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule) | resource |
| [azurerm_network_security_rule.testing_nsg_rules_out](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule) | resource |
| [azurerm_route.newrtsubnetsviaFW](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/route) | resource |
| [azurerm_route.subnetsviaFW](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/route) | resource |
| [azurerm_route_table.routetable](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/route_table) | resource |
| [azurerm_subnet.subnet](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) | resource |
| [azurerm_subnet_network_security_group_association.nsgassociation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet_network_security_group_association) | resource |
| [azurerm_subnet_route_table_association.rtassociation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet_route_table_association) | resource |
| [azurerm_network_security_group.nsg](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/network_security_group) | data source |
| [azurerm_resources.networks](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.nsgs](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_resources.routetables](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resources) | data source |
| [azurerm_route_table.routetable](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/route_table) | data source |
| [azurerm_subnet.subnets](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/subnet) | data source |
| [azurerm_virtual_network.vnet](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/virtual_network) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_application"></a> [application](#input\_application) | Provide the name of the application being subnetted | `string` | n/a | yes |
| <a name="input_buildagent"></a> [buildagent](#input\_buildagent) | Used to determine if running inside a build runner with MSI or not. | `bool` | `false` | no |
| <a name="input_cidr"></a> [cidr](#input\_cidr) | Provide the desired CIDR range or size for this application (single subnet) | `string` | `null` | no |
| <a name="input_cidrs"></a> [cidrs](#input\_cidrs) | Provide the desired CIDR ranges or sizes for this application (multiple subnet) | `list(string)` | `[]` | no |
| <a name="input_location"></a> [location](#input\_location) | Provide the desired location for this subnet | `string` | n/a | yes |
| <a name="input_nsg_ordinal"></a> [nsg\_ordinal](#input\_nsg\_ordinal) | The ordinal to use for nsg rule indexing (default: autocalc) | `number` | `null` | no |
| <a name="input_test_mode"></a> [test\_mode](#input\_test\_mode) | Place the application into test mode (protected traffic) | `bool` | `false` | no |
| <a name="input_test_rules"></a> [test\_rules](#input\_test\_rules) | Provide a list of nsg rules which facilitate application testing and access | <pre>list(object(<br>    {<br>      name                                 = string<br>      access                               = string<br>      direction                            = string<br>      destinationAddressPrefix             = optional(string, null)<br>      destinationAddressPrefixes           = optional(list(string), null)<br>      destinationApplicationSecurityGroups = optional(list(string), null)<br>      destinationPortRange                 = string<br>      protocol                             = string<br>      sourceAddressPrefix                  = optional(string, null)<br>      sourceAddressPrefixes                = optional(list(string), null)<br>      sourceApplicationSecurityGroups      = optional(list(string), null)<br>      sourcePortRange                      = string<br>    }<br>  ))</pre> | `[]` | no |
| <a name="input_tiers"></a> [tiers](#input\_tiers) | Provide the names of any application tiers within this application (default: none) | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_routetable"></a> [routetable](#output\_routetable) | An app specific route table if one was created |
| <a name="output_subnets"></a> [subnets](#output\_subnets) | The subnets that were created by the module |
<!-- END_TF_DOCS -->

## Examples

### A single application subnet

The example below will create a single application subnet.

* The application will be called "testapp", this must be unique as its used to name resources such as nsg rules and subnets
* The subnet will be created using the supplied CIDR range in the landing zones vnet for the specified region (uksouth).
* The application is configured in test mode (test_mode=true), which will block traffic, but permit the rules within the test_rules list.
* The ordinal for the nsg rules will be automatically calculated, but can be overriden, using the optional variable nsg_ordinal (number)
* Relevant routes will be injected to ensure that traffic correctly flows via the NVAs

        module "myappsubnet" {
            source = "./modules/subnet"
            location = "uksouth"
            cidr = "192.168.0.0/29"
            test_mode = true
            application = "testapp"
            test_rules = [
                {
                    name                                 = "Internet-Access"
                    access                               = "Allow"
                    direction                            = "Outbound"
                    destinationAddressPrefix             = "Internet"
                    destinationPortRange                 = "*"
                    protocol                             = "Tcp"
                    sourcePortRange                      = "*"
                },
                {
                    name                                 = "3389-Access"
                    access                               = "Allow"
                    direction                            = "Inbound"
                    destinationPortRange                 = "3389"
                    protocol                             = "Tcp"
                    sourceAddressPrefix                  = "*"
                    sourcePortRange                      = "*"
                },        
            ]
        }

### A multi tier application with multiple subnets

The example below will create a set of application subnets for a multi tier application.

* The application will be called "multitier", this must be unique as its used to name resources such as nsg rules and subnets, each subnet will have its tier name appended.
* 2 subnets will be created using the supplied CIDR ranges in the landing zones vnet for the specified region (uksouth), one subnet for app, and one subnet for db tier.
* The application is configured in test mode (test_mode=true), which will block traffic, but permit the rules within the test_rules list, and between application subnet tiers.
* The nsg ordinal has been overridden and nsg rules will be created from starting ordinal 1000
* An app specific routes table will be created to facilitate correct inter tier flows, and routes will be injected to ensure all other traffic correctly flows via the NVAs

        module "multitierapp" {
            source = "./modules/subnet"
            location = "uksouth"
            cidrs = ["192.168.0.136/29","192.168.0.144/29"]
            tiers = ["app","db"]
            test_mode = true
            application = "multitier"
            nsg_ordinal = 1000
            test_rules = [
                {
                    name                                 = "Internet-Access"
                    access                               = "Allow"
                    direction                            = "Outbound"
                    destinationAddressPrefix             = "Internet"
                    destinationPortRange                 = "*"
                    protocol                             = "Tcp"
                    sourcePortRange                      = "*"
                },
                {
                    name                                 = "3389-Access"
                    access                               = "Allow"
                    direction                            = "Inbound"
                    destinationPortRange                 = "3389"
                    protocol                             = "Tcp"
                    sourceAddressPrefix                  = "*"
                    sourcePortRange                      = "*"
                },        
            ]
        }
