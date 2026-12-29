variable "subnet_nsg_associations" {
  description = "Subnet and NSG association configuration"

  type = map(object({

    # Mandatory arguments
    subnet_name         = string
    virtual_network_name = string
    resource_group_name = string
    nsg_name            = string

    # Optional arguments
    timeouts = optional(object({
      create = optional(string, "90m")
      read   = optional(string, "5m")
      delete = optional(string, "90m")
    }), {})

  }))
}
