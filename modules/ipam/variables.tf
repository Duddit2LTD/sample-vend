variable "address_space" {
  type = string
  description = "Either a CIDR which has been previously reserved, or a subnet size to be leveraged during a reservation"
}

variable "production" {
  type = bool
  description = "Determines if the network being requested is production or non production (default: production)"
  default = true
}

variable "regional_site_code" {
  type = string
  description = "The regional site code"  
}

variable "regional_country_code" {
  type = string
  description = "The regional country code"  
}

variable "regional_prod_cidr" {
  type = string
  description = "The regional cidr to use for prod reservations"
}

variable "regional_nonprod_cidr" {
  type = string
  description = "The regional cidr to use for non-prod reservations"  
}

variable "network_name" {
  type = string
  description = "The name of the network"
}