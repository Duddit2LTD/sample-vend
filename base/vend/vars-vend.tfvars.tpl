  ADO_PROJECT = {target_project}

  location = "INSERT LOCATION FOR THIS ENVIRONMENT"
  workload_name = {workload_name}
  workload_environment = {workload_environment}
 
  
  subscription_id = null
  subscription_archetype = "Corp"
  subscription_type = "Production"
  subscription_budget = 100
  subscription_workload = "app"
  
  company_prefix = "fbd"

  tags = {
    workload_criticality = "High"
    workload_data_classification = "Sensitive"
    operations_team = "Cloud Operations"
    business_unit = "IT"
    cost_center = "IT"
  }

  keyvault_enabled = true
  des_enabled = true
  
  alert_webhooks = []
  alert_emails = []

  virtual_network_enabled = true
  virtual_network_address_space = null
  private_link_subnet_size = 28
  private_link_subnet_override = null
  link_pdns = true
  dnsservers = null
  hub_peering_enabled = true
  network_watcher_enabled = true
  deploy_nsg_baseline = true
  nsg_baseline_start_ordinal = 100
  custom_nsg_rules = []

  role_assignment_enabled = true
  managed_identities = []
  subscription_owners = []
  admin_owners = []
  role_assignments = []
  
  create_sp = false
  role_appowner_id = null
  role_netops_id = null
  role_secops_id = null
  role_subowners_id = null
  
  cicd_agent_enabled  = true
  cicd_agent_adminuser = "fbdadm"
  cicd_agent_sku = "Standard_B2ms"
  cicd_agent_os = "Linux"
  cicd_agent_asgs = []
  cicd_agent_image_id = null
  cicd_agent_image_reference = {
    publisher = "canonical"
    offer = "0001-com-ubuntu-server-jammy"
    sku = "22_04-lts-gen2"
    version = "latest"
  }  
  cicd_agent_min_agents = 0
  cicd_agent_max_agents = 2
  cicd_agent_timeout = 5
  cicd_agent_refresh_agents = false

  cicd_setup_ado_agent = true
  cicd_enable_appdev = true
  cicd_enable_appdev_reader = true
