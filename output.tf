output "association_ids" {
  description = "Subnet NSG association IDs"

  value = {
    for key, association in azurerm_subnet_network_security_group_association.association :
    key => association.id
  }
}

output "subnet_ids" {
  value = {
    for key, subnet in data.azurerm_subnet.subnet :
    key => subnet.id
  }
}

output "nsg_ids" {
  value = {
    for key, nsg in data.azurerm_network_security_group.nsg :
    key => nsg.id
  }
}
