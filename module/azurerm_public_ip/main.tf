resource "azurerm_public_ip" "preprod_pip" {
    for_each = var.pip_detail

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  allocation_method   = each.value.allocation_method
}