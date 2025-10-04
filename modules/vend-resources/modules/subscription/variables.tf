variable "subscription_id" {
  type        = string
  default     = ""
  nullable    = false
  description = <<DESCRIPTION
The id of the pre existing subscription to be used to create resources.

The string must be comprised of a-z, A-Z, 0-9, - and _.
The maximum length is 63 characters.

DESCRIPTION
  validation {
    condition     = can(regex("^$|^[a-f\\d]{4}(?:[a-f\\d]{4}-){4}[a-f\\d]{12}$", var.subscription_id))
    error_message = "Must be a GUID in the format xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx. All letters must be lowercase."
  }
}
