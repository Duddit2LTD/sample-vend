module "vend" {
  source = "./modules/vend"
  providers = {
    azuread = azuread
    azapi = azapi
  }
  
  BUILDAGENT = var.BUILDAGENT
  elz = local.core_data 

  location = var.location
  workload_name =  var.workload_name
  workload_environment = var.workload_environment

  subscription_id = var.subscription_id
  subscription_archetype = var.subscription_archetype
  subscription_budget = var.subscription_budget
  subscription_workload = var.subscription_workload

  company_prefix = var.company_prefix

  tags = var.tags

  keyvault_enabled = var.keyvault_enabled
  des_enabled = var.des_enabled
  
  alert_webhooks = var.alert_webhooks
  alert_emails = var.alert_emails

  virtual_network_enabled = var.virtual_network_enabled
  virtual_network_address_space = var.virtual_network_address_space
  private_link_subnet_size = var.private_link_subnet_size
  private_link_subnet_override = var.private_link_subnet_override
  link_pdns = var.link_pdns
  dnsservers = var.dnsservers
  hub_peering_enabled = var.hub_peering_enabled
  network_watcher_enabled = var.network_watcher_enabled
  deploy_nsg_baseline = var.deploy_nsg_baseline
  nsg_baseline_start_ordinal = var.nsg_baseline_start_ordinal
  custom_nsg_rules = var.custom_nsg_rules

  role_assignment_enabled = var.role_assignment_enabled
  managed_identities = var.managed_identities
  subscription_owners = var.subscription_owners
  admin_owners = var.admin_owners
  role_assignments = var.role_assignments
  
  create_sp = var.create_sp
  role_appowner_id = var.role_appowner_id
  role_netops_id = var.role_netops_id
  role_secops_id = var.role_secops_id
  role_subowners_id = var.role_subowners_id
  
  cicd_agent_enabled  = var.cicd_agent_enabled
  cicd_agent_adminuser = var.cicd_agent_adminuser
  cicd_agent_sku = var.cicd_agent_sku
  cicd_agent_os = var.cicd_agent_os
  cicd_agent_asgs = var.cicd_agent_asgs
  cicd_agent_image_id = var.cicd_agent_image_id
  cicd_agent_image_reference = var.cicd_agent_image_reference
  cicd_agent_min_agents = var.cicd_agent_min_agents
  cicd_agent_max_agents = var.cicd_agent_max_agents
  cicd_agent_timeout = var.cicd_agent_timeout
  cicd_agent_refresh_agents = var.cicd_agent_refresh_agents

  cicd_setup_ado_agent = var.cicd_setup_ado_agent
  cicd_enable_appdev = var.cicd_enable_appdev 
  cicd_enable_appdev_reader = var.cicd_enable_appdev_reader

  cicd_ado_project_name = var.ADO_PROJECT
  cicd_ado_project_repo = var.ADO_REPO

  cicd_ado_project_id = module.ado_project.project_id
  cicd_ado_vargroup_name = module.ado_repovars.vargroup_name

}