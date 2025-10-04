variable "location" {
  description = "Location of the workload"
  type        = string
}

variable "name_prefix" {
  description = "Name prefix for the workload"
  type        = string
}

variable "workload_name" {
  description = "Name for the workload"
  type        = string
}

variable "workload_environment" {
  description = "Environment for the workload"
  type        = string
}

variable "vnet" {
  description = "Vnet for the jumpbox"
  type        = string
}

variable "vnet_rg" {
  description = "Vnet resource group"
  type        = string
}

variable "subnet" {
  description = "Subnet"
  type        = string
}

variable "asgs" {
  description = "A distinct list of asgs"
  type        = list(string)
}

variable "key_vault" {
  description = "Keyvault"
  type        = string
}

variable "des" {
  description = "des"
  type        = string
}

variable "tags" {
  type        = map(string)
  description = "Provide your baseline tags to be used on resources"
}

variable "username" {
  type        = string
  description = "Username for admin"
  default     = "fbdadmin"
}

variable "image" {
  type = object(
    {
      id        = optional(string, null)
      publisher = optional(string, null)
      offer     = optional(string, null)
      sku       = optional(string, null)
      version   = optional(string, null)
    }
  )
  description = "Image Details for VM"
  default = {
    id        = "/subscriptions/2e5c0110-e3a0-4491-9f24-5b212720a65d/resourceGroups/fbd-p-eun-ss-avd-workload-rg/providers/Microsoft.Compute/galleries/fbd_p_eun_avd_gallery/images/AVDMASTERTDCE"
    publisher = null # "microsoftvisualstudio"
    offer     = null # "visualstudio2022"
    sku       = null # "vs-2022-comm-latest-ws2022" # ent
    version   = null # "latest"
  }
}

variable "avdhosts" {
  type    = list(string)
  default = []
}

variable "security_group" {
  type        = string
  description = "Provide the group to be used to secure access to the avd pool"
  default     = null
}

variable "set_security_group" {
  type        = bool
  description = "Provide the group to be used to secure access to the avd pool"
  default     = false
}

variable "script" {
  type        = string
  description = "Provide a setup script to execute if required."
  default     = null
}

variable "enable_clipboard" {
  type        = bool
  description = "Enable the clipboard on the VDI hosts"
  default     = false
}

variable "adjoinuser" {
  type = string
  sensitive = true
  description = "The AD user to join the machine with"
  default = null
}

variable "adjoinpwd" {
  type = string
  sensitive = true
  description = "The AD user password to join the machine with"
  default = null
}

variable "domainname" {
  type = string
  sensitive = true
  description = "The AD domain in fqdn dns format"
  default = null
}

variable "oupath" {
  type = string
  sensitive = true
  description = "The ou path to join the machine to"
  default = null
}