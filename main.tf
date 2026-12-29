
resource "azurerm_subnet_network_security_group_association" "association" {

  for_each = var.subnet_nsg_associations

  subnet_id = data.azurerm_subnet.subnet[each.key].id

  network_security_group_id = data.azurerm_network_security_group.nsg[
    each.key
  ].id

  timeouts {
    create = each.value.timeouts.create
    read   = each.value.timeouts.read
    delete = each.value.timeouts.delete
  }
}
