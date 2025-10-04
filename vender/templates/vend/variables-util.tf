variable "BOOTSTRAP" {
  description = "Internal variable, set to true the platform is being bootstrapped, this will enable public access to the storage to facilitate the state being migrated."
  type = bool
  default = false
}

variable "BOOTSTRAPPED" {
  description = "Internal variable, set during bootstrap to indicate what bootstrap level the platform is at."
  type = number
  default = null
}

