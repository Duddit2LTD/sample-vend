variable "location" {
  description = "Location to deploy the storage account into."
  type        = string
}
variable "name_prefix" {
  description = "The name prefix for this workload"
  type        = string
}
variable "tags" {
  type = map(any)
  default = {
  }
}
variable "create_cmk" {
  type = bool
  default = false
}
variable "rsv_key_uri" {
  type    = string
  default = null
}
variable "rsv_key_id" {
  type    = string
  default = null  
}
variable "keyvault_id" {
  type    = string
  default = null  
}
variable "keyvault_uri" {
  type    = string
  default = null  
}
variable "storage_key_name" {
  type    = string
  default = null  
}
variable "create_peps" {
  type = bool
  default = false
}
variable "create_backup" {
  type = bool
  default = false
}
variable "create_asr" {
  type = bool
  default = false
}
variable "subnet_id" {
  type    = string
  default = null
}

variable "dns_zones" {
  type = map(string)
  default = {
  }
}

variable "backup_policies_vm" {
  description = "A list of map of backup policy objects where the key is the name of the policy. Review Azure documentation for comprehensive information."
  type = map(object({
    timezone                       = optional(string, "UTC") # [Allowed values](https://jackstromberg.com/2017/01/list-of-time-zones-consumed-by-azure/)
    policy_type                    = optional(string, "V2")  # set to V1 or V2, see [here](https://learn.microsoft.com/en-us/azure/backup/backup-azure-vms-enhanced-policy?tabs=azure-portal)
    instant_restore_retention_days = optional(number)        # Between 1-5 for var.policy_type V1, 1-30 for V2, or 5 if frequency is weekly.

    backup_frequency               = string                  # Frequency of backup, supported values 'Hourly', 'Daily', 'Weekly'
    backup_time                    = string                  # Time of day to perform backup in 24h format, e.g. 23:00
    backup_hour_interval           = optional(number)        # Interval of which backup is triggered. Allowed values are: 4, 6, 8 or 12. Used if backup_frequency is set to Hourly.
    backup_hour_duration           = optional(number)        # Duration of the backup window in hours. Value between 4 and 24. Used if backup_frequency is Hourly. Must be a multiplier of backup_hour_interval
    backup_weekdays                = optional(list(string))  # The days of the week to perform backups on     

    retention = optional(object({
      daily_backups_retention   = optional(number)           # Number of daily backups to retain, must be between 7-9999. Required if backup_frequency is Daily
      weekly_backups_retention  = optional(number)           # Number of weekly backups to retain, must be between 1-9999. 
      weekdays                  = optional(list(string))     # The day in the week of backups to retain. Used for weekly retention.
      monthly_backups_retention = optional(number)           # Number of monthly backups to retain, must be between 1-9999. 
      months_weekdays           = optional(list(string))     # The day in the week of backups to retain. Used for monthly retention configuration
      months_weeks              = optional(list(string))     # Weeks of the month to retain backup of. Must be First, Second, Third or Last. Used for monthly retention configuration
      months_days               = optional(list(number))     # The days in the month to retain backups of. Must be between 1-31. Used for monthly retenion configuration
      months_include_last_days  = optional(bool, false)      # Whether to include last day of month, used if either months_weekdays, months_weeks or months_days is set. 
      yearly_backups_retention  = optional(number)           # Number of yearly backups to retain, must be between 1-9999. 
      yearly_months             = optional(list(string))     # The months of the year to retain backups of. Values most be names of the month with capital case. Used for yearly retention configuration
      yearly_weekdays           = optional(list(string))     # The day in the week of backups to retain. Used for yearly retention configuration
      yearly_weeks              = optional(list(string))     # Weeks of the month to retain backup of. Must be First, Second, Third or Last. Used for yearly retention configuration
      yearly_days               = optional(list(number))     # The days in the month to retain backups of. Must be between 1-31. Used for monthly retention configuration
      yearly_include_last_days  = optional(bool, false)      # Whether to include last day of month, used if either months_weekdays, months_weeks or months_days is set. 

    }))
  }))
  default = {}
}

variable "recovery_point_retention_in_minutes" {
  type = number
  default = 24 * 60
}

variable "application_consistent_snapshot_frequency_in_minutes" {
  type = number
  default = 4 * 60
}