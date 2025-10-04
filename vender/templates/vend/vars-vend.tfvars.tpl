location             = "${location}"

# Supply a name for this environment if required, otherwise the name will be derived purely from the workload name
workload_environment = "${environment}"

subscription_id        = ""
subscription_archetype = "${archetype}"
subscription_type      = "${subtype}"
subscription_budget    = 100
subscription_workload  = "app"

tags = {
  applicationowner       = "IT"
  applicationname        = "${workload}"
  applicationsupportteam = "infrastructure & hybrid cloud"
  backup                 = "Rubrik"
  change-request-ref     = "N/A"
  costcentre             = "IT"
  iac-or-portal          = "iac"
  creationdate           = "${date}"
  createdby              = "Cloud Operations"
  disasterrecovery       = "false"
  environment            = "dev"
  matternumber           = "N/A"
  notes                  = "Landingzone for ${workload} ${environment}"    
}



keyvault_enabled = true
des_enabled      = true

alert_webhooks = []
alert_emails   = []

virtual_network_enabled       = true
virtual_network_address_space = "${subnet}"
private_link_subnet_size      = 27
private_link_subnet_override  = null
link_pdns                     = true
dnsservers                    = null
hub_peering_enabled           = true
network_watcher_enabled       = true
deploy_nsg_baseline           = true
nsg_baseline_start_ordinal    = 100
custom_nsg_rules              = []
use_1918_routes               = false

role_assignment_enabled = true
managed_identities      = []
subscription_owners     = []
admin_owners            = []
role_assignments        = []

create_sp         = false
role_appowner_id  = null
role_netops_id    = null
role_secops_id    = null
role_subowners_id = null

cicd_agent_enabled   = true
cicd_agent_adminuser = "fbdadm"
cicd_agent_sku       = "Standard_B2ms"
cicd_agent_os        = "Linux"
cicd_agent_asgs      = []
cicd_agent_image_id  = null
cicd_agent_image_reference = {
  publisher = "canonical"
  offer     = "0001-com-ubuntu-server-jammy"
  sku       = "22_04-lts-gen2"
  version   = "latest"
}
cicd_agent_min_agents     = 1
cicd_agent_max_agents     = 2
cicd_agent_timeout        = 60
cicd_agent_refresh_agents = false

cicd_setup_identity       = true
cicd_enable_appdev        = true
cicd_enable_appdev_reader = true

recovery_create_rsv_backup = false
recovery_create_rsv_asr    = false
rsv_use_private_endpoint   = false

# Create this environment as a region pair

create_paired                        = ${paired}
paired_subscription_id               = ""
paired_virtual_network_address_space = "${subnet}"

# Create AVD jumpboxes
avd_count = 0