## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_azapi"></a> [azapi](#requirement\_azapi) | ~>1.10.0 |
| <a name="requirement_azuread"></a> [azuread](#requirement\_azuread) | ~>2.41.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~>3.69.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_azuread"></a> [azuread](#provider\_azuread) | 2.41.0 |
| <a name="provider_azurerm.subscription"></a> [azurerm.subscription](#provider\_azurerm.subscription) | 3.69.0 |
| <a name="provider_time"></a> [time](#provider\_time) | 0.9.1 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_cicdagent"></a> [cicdagent](#module\_cicdagent) | ./modules/cicd | n/a |
| <a name="module_diagstorage"></a> [diagstorage](#module\_diagstorage) | ./modules/diagstorage | n/a |
| <a name="module_keyvault"></a> [keyvault](#module\_keyvault) | ./modules/keyvaultwithcmk | n/a |
| <a name="module_managedidentities"></a> [managedidentities](#module\_managedidentities) | ./modules/managedidentities | n/a |
| <a name="module_naming_cicd"></a> [naming\_cicd](#module\_naming\_cicd) | Azure/naming/azurerm | n/a |
| <a name="module_naming_core"></a> [naming\_core](#module\_naming\_core) | Azure/naming/azurerm | n/a |
| <a name="module_network"></a> [network](#module\_network) | ./modules/vnet | n/a |
| <a name="module_region"></a> [region](#module\_region) | claranet/regions/azurerm | 6.1.0 |
| <a name="module_roleassignments"></a> [roleassignments](#module\_roleassignments) | ./modules/roleassignment | n/a |
| <a name="module_roleassignments_mi"></a> [roleassignments\_mi](#module\_roleassignments\_mi) | ./modules/roleassignment | n/a |
| <a name="module_roleassignments_sp"></a> [roleassignments\_sp](#module\_roleassignments\_sp) | ./modules/roleassignment | n/a |
| <a name="module_security_center"></a> [security\_center](#module\_security\_center) | ./modules/securitycenter | n/a |
| <a name="module_serviceprincipal"></a> [serviceprincipal](#module\_serviceprincipal) | ./modules/serviceprincipal | n/a |
| <a name="module_subscription"></a> [subscription](#module\_subscription) | ./modules/subscription | n/a |
| <a name="module_subscription_budget"></a> [subscription\_budget](#module\_subscription\_budget) | ./modules/subscription_budget | n/a |
| <a name="module_tf_pim_assignment_eligable_appowner"></a> [tf\_pim\_assignment\_eligable\_appowner](#module\_tf\_pim\_assignment\_eligable\_appowner) | ./modules/pim | n/a |
| <a name="module_tf_pim_assignment_eligable_appowner_reader"></a> [tf\_pim\_assignment\_eligable\_appowner\_reader](#module\_tf\_pim\_assignment\_eligable\_appowner\_reader) | ./modules/pim | n/a |
| <a name="module_tf_pim_assignment_eligable_netops"></a> [tf\_pim\_assignment\_eligable\_netops](#module\_tf\_pim\_assignment\_eligable\_netops) | ./modules/pim | n/a |
| <a name="module_tf_pim_assignment_eligable_owners"></a> [tf\_pim\_assignment\_eligable\_owners](#module\_tf\_pim\_assignment\_eligable\_owners) | ./modules/pim | n/a |
| <a name="module_tf_pim_assignment_eligable_owners_reader"></a> [tf\_pim\_assignment\_eligable\_owners\_reader](#module\_tf\_pim\_assignment\_eligable\_owners\_reader) | ./modules/pim | n/a |
| <a name="module_tf_pim_assignment_eligable_secops"></a> [tf\_pim\_assignment\_eligable\_secops](#module\_tf\_pim\_assignment\_eligable\_secops) | ./modules/pim | n/a |

## Resources

| Name | Type |
|------|------|
| [azuread_group.tf_group_appsupport](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/group) | resource |
| [azuread_group.tf_group_netops](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/group) | resource |
| [azuread_group.tf_group_owners](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/group) | resource |
| [azuread_group.tf_group_secops](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/group) | resource |
| [azuread_group_member.bastion_user_appsupport](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/group_member) | resource |
| [azuread_group_member.bastion_user_subowner](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/group_member) | resource |
| [azuread_group_member.tf_group_appsupport_members](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/group_member) | resource |
| [azuread_group_member.tf_group_netops_members](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/group_member) | resource |
| [azuread_group_member.tf_group_owners_members](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/group_member) | resource |
| [azuread_group_member.tf_group_secops_members](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/group_member) | resource |
| [azurerm_cost_anomaly_alert.cost_anomaly_alert](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cost_anomaly_alert) | resource |
| [azurerm_monitor_action_group.primary_alerts](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_action_group) | resource |
| [azurerm_monitor_activity_log_alert.core_resourcehealth_alert](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_activity_log_alert) | resource |
| [azurerm_monitor_activity_log_alert.core_servicehealth_alert](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_activity_log_alert) | resource |
| [azurerm_private_endpoint.diagstorage-pep](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_endpoint) | resource |
| [azurerm_private_endpoint.keyvault-pep](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_endpoint) | resource |
| [azurerm_resource_group.cicd](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [azurerm_resource_group.core](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [time_sleep.wait_for_pim](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |
| [azuread_client_config.current](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/data-sources/client_config) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_admin_owners"></a> [admin\_owners](#input\_admin\_owners) | List of administrative owners (objectid) relative to this workload, who are given ownership of any components that require oversight. | `list(string)` | `[]` | no |
| <a name="input_alert_emails"></a> [alert\_emails](#input\_alert\_emails) | Provide a list of email alert destinations, and associated email addresses | <pre>list(object(<br>    {<br>      name  = string<br>      email = string<br>      use_common_schema = optional(bool,true)<br>    }))</pre> | `[]` | no |
| <a name="input_alert_webhooks"></a> [alert\_webhooks](#input\_alert\_webhooks) | Provide a list of webhook alert destinations, and associated URLS | <pre>list(object(<br>    {<br>      name  = string<br>      webhook = string<br>      use_common_schema = optional(bool,true)<br>    }))</pre> | `[]` | no |
| <a name="input_business_unit"></a> [business\_unit](#input\_business\_unit) | The business unit to use for this landing zone in default tagging | `string` | n/a | yes |
| <a name="input_cicd_agent_adminuser"></a> [cicd\_agent\_adminuser](#input\_cicd\_agent\_adminuser) | Administrative username for cicd agent | `string` | n/a | yes |
| <a name="input_cicd_agent_asgs"></a> [cicd\_agent\_asgs](#input\_cicd\_agent\_asgs) | List of asgs to be assigned to the cicd agent if required | `list(string)` | `[]` | no |
| <a name="input_cicd_agent_enabled"></a> [cicd\_agent\_enabled](#input\_cicd\_agent\_enabled) | Should Azure Devops cicd agent and storage area be vended / amended. | `bool` | `true` | no |
| <a name="input_cicd_agent_image_id"></a> [cicd\_agent\_image\_id](#input\_cicd\_agent\_image\_id) | Image id to be utilised for CICD agent, can leverage pre-existing images from gallery locations | `string` | `null` | no |
| <a name="input_cicd_agent_image_reference"></a> [cicd\_agent\_image\_reference](#input\_cicd\_agent\_image\_reference) | Specify the image reference to use for the CICD agent, should be null if supplying an image id | <pre>object(<br>    {<br>      publisher = string<br>      offer     = string<br>      sku       = string<br>      version   = string<br>    }<br>  )</pre> | <pre>{<br>  "offer": "0001-com-ubuntu-minimal-mantic",<br>  "publisher": "canonical",<br>  "sku": "minimal-23_10-gen2",<br>  "version": "latest"<br>}</pre> | no |
| <a name="input_cicd_agent_os"></a> [cicd\_agent\_os](#input\_cicd\_agent\_os) | OS for CICD agent, Linux or Windows | `string` | `"Linux"` | no |
| <a name="input_cicd_agent_sku"></a> [cicd\_agent\_sku](#input\_cicd\_agent\_sku) | The virtual machine sku to utilise for the cicd agent | `string` | `"Standard_B2ms"` | no |
| <a name="input_cicd_enable_appdev"></a> [cicd\_enable\_appdev](#input\_cicd\_enable\_appdev) | Allow application developer role for CICD agent to facilitate app registration creation and management.  High security environments will default to off and central control of application registrations. | `bool` | `true` | no |
| <a name="input_company_prefix"></a> [company\_prefix](#input\_company\_prefix) | Three letter company prefix to utilise when naming subscriptions | `string` | `"mycorp"` | no |
| <a name="input_cost_center"></a> [cost\_center](#input\_cost\_center) | The cost centre to use for this landing zone in tagging | `string` | n/a | yes |
| <a name="input_create_sp"></a> [create\_sp](#input\_create\_sp) | Should a service principal be created for this subscription to support CICD activities, normally a CICD agent can leverage system assigned managed identity to limit blast radius. | `bool` | `false` | no |
| <a name="input_custom_nsg_rules"></a> [custom\_nsg\_rules](#input\_custom\_nsg\_rules) | Custom NSG Rules, and any asgs with priorities from nsg\_baseline\_start\_ordinal+100 through to 4000 | <pre>list(object(<br>    {<br>      name                                = string<br>      priority                            = number<br>      access                              = string<br>      direction                           = string<br>      destinationAddressPrefix            = optional(string,null)<br>      destinationAddressPrefixes          = optional(list(string),[])<br>      destinationApplicationSecurityGroup = optional(string,"")<br>      destinationPortRange                = string<br>      protocol                            = string<br>      sourceAddressPrefix                 = optional(string,null)<br>      sourceAddressPrefixes               = optional(list(string),[])<br>      sourceApplicationSecurityGroup      = optional(string,"")<br>      sourcePortRange                     = string<br>    }<br>  ))</pre> | `[]` | no |
| <a name="input_deploy_nsg_baseline"></a> [deploy\_nsg\_baseline](#input\_deploy\_nsg\_baseline) | Deploy the NSG baseline configuration for the virtual network | `bool` | `true` | no |
| <a name="input_des_enabled"></a> [des\_enabled](#input\_des\_enabled) | Should a disk encryption set be deployed within the subscription for IaaS CMK | `bool` | `true` | no |
| <a name="input_dnsservers"></a> [dnsservers](#input\_dnsservers) | n/a | `list(string)` | `null` | no |
| <a name="input_elz"></a> [elz](#input\_elz) | The ELZ data package to utilise for configuration | `object(any)` | n/a | yes |
| <a name="input_hub_peering_enabled"></a> [hub\_peering\_enabled](#input\_hub\_peering\_enabled) | Determines if the LZ virtual network is peered with the respective regional hub | `bool` | `true` | no |
| <a name="input_keyvault_enabled"></a> [keyvault\_enabled](#input\_keyvault\_enabled) | Should the subscription be given a default keyvault for CMK and other secrets | `bool` | `true` | no |
| <a name="input_link_pdns"></a> [link\_pdns](#input\_link\_pdns) | Should this subnet link private dns zones, if not any components will need external dns resolution to be functional | `bool` | `false` | no |
| <a name="input_location"></a> [location](#input\_location) | The primary location of resources deployed by this module. | `string` | n/a | yes |
| <a name="input_managed_identities"></a> [managed\_identities](#input\_managed\_identities) | List of user assigned managed identities to be created in the subscription.<br>This facilitates scoped permissions where you do not wish to pass wider RBAC to devops teams. | `list(string)` | `[]` | no |
| <a name="input_network_watcher_enabled"></a> [network\_watcher\_enabled](#input\_network\_watcher\_enabled) | Determines if network watcher should be deployed within the subscription | `bool` | `true` | no |
| <a name="input_nsg_baseline_start_ordinal"></a> [nsg\_baseline\_start\_ordinal](#input\_nsg\_baseline\_start\_ordinal) | Starting ordinal for nsg baseline | `number` | `100` | no |
| <a name="input_operations_team"></a> [operations\_team](#input\_operations\_team) | The operations team to state for this landing zone in default tagging | `string` | n/a | yes |
| <a name="input_private_link_subnet_override"></a> [private\_link\_subnet\_override](#input\_private\_link\_subnet\_override) | Override the private link subnet with a specific full cidr network range | `string` | `null` | no |
| <a name="input_private_link_subnet_size"></a> [private\_link\_subnet\_size](#input\_private\_link\_subnet\_size) | Provide the subnet size (CIDR format) for the private link subnet, or 0 to disable | `number` | `28` | no |
| <a name="input_repo_prefix"></a> [repo\_prefix](#input\_repo\_prefix) | Prefix to include for devops projects and repos naming | `string` | `""` | no |
| <a name="input_role_appowner_id"></a> [role\_appowner\_id](#input\_role\_appowner\_id) | Provide a specific app owners roleid if overriding defaults | `string` | `null` | no |
| <a name="input_role_assignment_enabled"></a> [role\_assignment\_enabled](#input\_role\_assignment\_enabled) | Whether to create role assignments.<br>If enabled, supply the list of role assignments in `var.role_assignments`. | `bool` | `true` | no |
| <a name="input_role_assignments"></a> [role\_assignments](#input\_role\_assignments) | Supply a list of objects containing the details of the role assignments to create.<br><br>Object fields:<br><br>- `principal_id`: The directory/object id of the principal to assign the role to, or using autoresolve, use: serviceprinciple for the created service principle(s), or the name of a requested managed identity<br>- `definition`: The role definition to assign. Either use the name or the role definition resource id.<br>- `relative_scope`: Scope relative to the created subscription. Leave blank for subscription scope, or select external scope for more powerful rbac<br><br>E.g.<pre>terraform<br>role_assignments = [<br>  # Example using role definition name:<br>  {<br>    principal_id   = "00000000-0000-0000-0000-000000000000",<br>    definition     = "Contributor",<br>    relative_scope = "",<br>  },<br>  # Example using role definition id and RG scope:<br>  {<br>    principal_id   = "11111111-1111-1111-1111-111111111111",<br>    definition     = "/providers/Microsoft.Management/managementGroups/mymg/providers/Microsoft.Authorization/roleDefinitions/aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa",<br>    relative_scope = "/resourceGroups/MyRg",<br>  }<br>]</pre> | <pre>list(object({<br>    principal_id   = string,<br>    definition     = string,<br>    relative_scope = string,<br>  }))</pre> | `[]` | no |
| <a name="input_role_netops_id"></a> [role\_netops\_id](#input\_role\_netops\_id) | Provide a specific network operators roleid if overriding defaults | `string` | `null` | no |
| <a name="input_role_secops_id"></a> [role\_secops\_id](#input\_role\_secops\_id) | Provide a specific security operators roleid if overriding defaults | `string` | `null` | no |
| <a name="input_role_subowners_id"></a> [role\_subowners\_id](#input\_role\_subowners\_id) | Provide a specific subscription owners roleid if overriding defaults | `string` | `null` | no |
| <a name="input_subscription_archetype"></a> [subscription\_archetype](#input\_subscription\_archetype) | Supply the archetype to place the subscription into, either Corp, Online, Sandbox, or provide a custom management group id | `string` | `"Sandbox"` | no |
| <a name="input_subscription_budget"></a> [subscription\_budget](#input\_subscription\_budget) | The budget to assign the subscription on a per monthly basis | `number` | `100` | no |
| <a name="input_subscription_id"></a> [subscription\_id](#input\_subscription\_id) | Supply the subscription id of a pre-existing subscription, which will be leveraged rather than creating a new one | `string` | `""` | no |
| <a name="input_subscription_owners"></a> [subscription\_owners](#input\_subscription\_owners) | List of subscription owners (objectid) relative to this workload, responsible for budget oversight and general ownership of the workload. | `list(string)` | `[]` | no |
| <a name="input_subscription_type"></a> [subscription\_type](#input\_subscription\_type) | Subscription type e.g. Production, Testing, Development or Sandbox (only Production will create a production subscription type), this is used to derive naming conventions and determine the subscription offer | `string` | `"Production"` | no |
| <a name="input_subscription_workload"></a> [subscription\_workload](#input\_subscription\_workload) | Defaults to app landing zones, however can be overrided including to null to remove slug moniker for infrastructure components | `string` | `"app"` | no |
| <a name="input_virtual_network_address_space"></a> [virtual\_network\_address\_space](#input\_virtual\_network\_address\_space) | Provide the address space for the primary virtual network (overriding integrated IPAM) | `string` | n/a | yes |
| <a name="input_virtual_network_enabled"></a> [virtual\_network\_enabled](#input\_virtual\_network\_enabled) | Determines if the LZ has a virtual network deployed | `bool` | `true` | no |
| <a name="input_workload_criticality"></a> [workload\_criticality](#input\_workload\_criticality) | Workload criticality, to use for this landing zone in default tagging | `string` | n/a | yes |
| <a name="input_workload_data_classification"></a> [workload\_data\_classification](#input\_workload\_data\_classification) | Workload data classification, to use for this landing zone in default tagging | `string` | n/a | yes |
| <a name="input_workload_environment"></a> [workload\_environment](#input\_workload\_environment) | Workload environment name used within naming of resources if required | `string` | `""` | no |
| <a name="input_workload_name"></a> [workload\_name](#input\_workload\_name) | Workload(s) name, used to create the subscription name and set naming conventions for the vended components. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_appsupport_group_id"></a> [appsupport\_group\_id](#output\_appsupport\_group\_id) | n/a |
| <a name="output_appsupport_group_name"></a> [appsupport\_group\_name](#output\_appsupport\_group\_name) | n/a |
| <a name="output_des_id"></a> [des\_id](#output\_des\_id) | n/a |
| <a name="output_keyvault_id"></a> [keyvault\_id](#output\_keyvault\_id) | n/a |
| <a name="output_keyvault_name"></a> [keyvault\_name](#output\_keyvault\_name) | n/a |
| <a name="output_keyvault_rg"></a> [keyvault\_rg](#output\_keyvault\_rg) | Support Components |
| <a name="output_netops_group_id"></a> [netops\_group\_id](#output\_netops\_group\_id) | n/a |
| <a name="output_netops_group_name"></a> [netops\_group\_name](#output\_netops\_group\_name) | n/a |
| <a name="output_network_asgs"></a> [network\_asgs](#output\_network\_asgs) | n/a |
| <a name="output_network_privatelink_subnet_id"></a> [network\_privatelink\_subnet\_id](#output\_network\_privatelink\_subnet\_id) | n/a |
| <a name="output_network_privatelink_subnet_name"></a> [network\_privatelink\_subnet\_name](#output\_network\_privatelink\_subnet\_name) | n/a |
| <a name="output_network_resource_group"></a> [network\_resource\_group](#output\_network\_resource\_group) | Network Components |
| <a name="output_network_route_table_id"></a> [network\_route\_table\_id](#output\_network\_route\_table\_id) | n/a |
| <a name="output_network_route_table_name"></a> [network\_route\_table\_name](#output\_network\_route\_table\_name) | n/a |
| <a name="output_network_security_group_id"></a> [network\_security\_group\_id](#output\_network\_security\_group\_id) | n/a |
| <a name="output_network_security_group_name"></a> [network\_security\_group\_name](#output\_network\_security\_group\_name) | n/a |
| <a name="output_network_vnet_id"></a> [network\_vnet\_id](#output\_network\_vnet\_id) | n/a |
| <a name="output_network_vnet_name"></a> [network\_vnet\_name](#output\_network\_vnet\_name) | n/a |
| <a name="output_owner_group_id"></a> [owner\_group\_id](#output\_owner\_group\_id) | n/a |
| <a name="output_owner_group_name"></a> [owner\_group\_name](#output\_owner\_group\_name) | RBAC groups |
| <a name="output_secops_group_id"></a> [secops\_group\_id](#output\_secops\_group\_id) | n/a |
| <a name="output_secops_group_name"></a> [secops\_group\_name](#output\_secops\_group\_name) | n/a |
| <a name="output_service_principal_client_id"></a> [service\_principal\_client\_id](#output\_service\_principal\_client\_id) | CiCD / Service Principals |
| <a name="output_service_principal_client_secret"></a> [service\_principal\_client\_secret](#output\_service\_principal\_client\_secret) | n/a |
| <a name="output_service_principal_id"></a> [service\_principal\_id](#output\_service\_principal\_id) | n/a |
| <a name="output_service_principal_object_id"></a> [service\_principal\_object\_id](#output\_service\_principal\_object\_id) | n/a |
| <a name="output_storage_account"></a> [storage\_account](#output\_storage\_account) | n/a |
| <a name="output_subscription_id"></a> [subscription\_id](#output\_subscription\_id) | n/a |
| <a name="output_vmss_id"></a> [vmss\_id](#output\_vmss\_id) | n/a |
