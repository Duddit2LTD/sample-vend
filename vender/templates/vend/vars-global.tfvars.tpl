company_prefix = "fbd"

# Specify a workload name if you want to override the default automatic naming convention 
workload_name = "${workload}"

# The environments to be created within this vend operation.
workload_environments = "${environments}"
workload_subtypes     = "${subtypes}"
workload_regions      = "${regions}"
workload_pairs        = "${paired}"

# Global params that affect all vends
keyvault_sku = "premium"

ado_target_project_name = "${project}"
ado_target_project_description = "${description}"
ado_target_repo_name = "${repo}"
ado_target_project_template = "Scrum"
ado_target_project_admins = []
ado_target_project_teams = {
    "Cloud Operations" = {
        description = "Cloud Operations team"
        members = []
        account_license_type = "professional"
        licensing_source     = "auto"
    }
    "Testing Team" = {    
        description = "Testing team"
        members = []
        account_license_type = "professional"
        licensing_source     = "auto"        
    }
}

rsv_backup_policies_vm = {
    standard_daily_weekly = {
        timezone                       = "UTC"
        backup_time                    = "00:00"
        backup_frequency               = "Daily"
        policy_type                    = "V2"
        instant_restore_retention_days = 2
        retention = {
            daily_backups_retention   = 7
            weekly_backups_retention  = 1 
            weekdays                  = ["Sunday"]
            months_weekdays           = ["Sunday"]
            months_weeks              = ["First"]
            months_days               = [1]
            months_include_last_days  = false 
        }
    }
}

