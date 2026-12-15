resource "azurerm_network_interface" "preprod_nic" {
    for_each = var.vm_detail
  name                = each.value.nic_name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.azurerm_subnet.subnet_data[each.key].id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = data.azurerm_public_ip.pip_data[each.key].id
  }
}

resource "azurerm_linux_virtual_machine" "preprod_linux_vm" {
    for_each = var.vm_detail

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  size                = each.value.size
  admin_username      = each.value.admin_username
  admin_password      = each.value.admin_password

  disable_password_authentication = false

  network_interface_ids = [
    azurerm_network_interface.preprod_nic[each.key].id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}

resource "azurerm_network_security_group" "preprod_nsg" {
    for_each = var.vm_detail

  name                = "${each.value.name}-nsg"
  location            = each.value.location
  resource_group_name = each.value.resource_group_name

  dynamic "security_rule" {
    for_each = each.value.security_rules
    iterator = rule

    content {
    name                       = rule.value.name
    priority                   = rule.value.priority
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = rule.value.destination_port_range
    source_address_prefix      = rule.value.source_address_prefix
    destination_address_prefix = "*"
    }
  }
}

resource "azurerm_network_interface_security_group_association" "preprod_nic_nsg_assoc" {
    for_each = var.vm_detail

  network_interface_id      = azurerm_network_interface.preprod_nic[each.key].id
  network_security_group_id = azurerm_network_security_group.preprod_nsg[each.key].id
}