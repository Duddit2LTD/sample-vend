variable "location" {
  description = "Location to deploy the vmss agents into."
  type        = string
}
variable "resource_group_name" {
  description = "Resource group to deploy the vmss agents into."
  type        = string  
}
variable "name_prefix" {
  description = "The name prefix for this workload"
  type        = string
}
variable "subnet_id" {
  description = "The subnet id to use for the vmss vnic"
  type        = string
}
variable "private_dns_zones" {
  description = "The private dns zones list"
  type        = map(string)
}
variable "asg_ids" {
  description = "The application security group ids to use"
  type        = list(string)
  default     = null
}
variable "keyvault_enabled" {
  description = "Defines if the CMK keyvault has been enabled"
  type        = bool
  default     = false
  validation {
    condition = var.keyvault_enabled == true
    error_message = "CICD agent deployment requires the keyvault and des components to be enabled"
  }
}
variable "keyvault_id" {
  description = "The keyvault id for the keyvault"
  type        = string
}
variable "keyvault_uri" {
  description = "The uri for the keyvault"
  type        = string
}
variable "des_id" {
  description = "The id of the disk encryption set"
  type        = string
  default     = null
  validation {
    condition = var.des_id != null
    error_message = "CICD agent deployment requires the keyvault and des components to be enabled"
  }  
}
variable "umi_id" {
  description = "The id of the user managed identity"
  type        = string
  default     = null
  validation {
    condition = var.umi_id != null
    error_message = "CICD agent deployment requires the user managed identity to be enabled"
  } 
}
variable "umi_client_principal_id" {
  description = "The principal of the user managed identity"
  type        = string
  default     = null
  validation {
    condition = var.umi_client_principal_id != null
    error_message = "CICD agent deployment requires the user managed identity to be enabled"
  } 
}
variable "adminuser" {
  type = string
  default = "cicdadminusr"  
}
variable "sku" {
  description = "The virtual machine sku to utilise"
  type        = string
  default     = "Standard_B2ms"
}
variable "ostype" {
  type = string
  default = "Linux"
  validation {
    condition = var.ostype == "Linux" || var.ostype == "Windows"
    error_message = "The ostype must be either Linux or Windows"
  }    
}
variable "source_image_reference" {
  type = object(
    {
      publisher = string
      offer     = string
      sku       = string
      version   = string
    }
  )
  default = null
}
variable "source_image_id" {
  type = string
  default = null
}
variable "blob_containers" {
  type = list(string)
  default = []
}
variable "tags" {
  type = map(any)
  default = {
  }
}
variable "setup_command" {
  type = string
  default = null
}
variable "paired_storage_account" {
  description = "Internal variable used to create region paired subscriptions."
  type = bool
  default = false
}
variable "setup_blobs" {
  description = "Blobs created by primary subscription"
  type = list(string)
  default = []
}
variable "storage_account_id" {
  description = "Storage Account id if supplied to upload data into."
  type = string
  default = null
}
variable "storage_account_name" {
  description = "Storage Account name if supplied to upload data into."
  type = string
  default = null
}
