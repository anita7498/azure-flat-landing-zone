module "resource_group" {
  source = "../../module/azurerm_resource_group"
  rg_detail = var.resource_group
}

module "virtual_network" {
    depends_on = [ module.resource_group ]
  source = "../../module/azurerm_virtual_network"
  vnet_detail = var.vnet_details
}

module "subnet" {
    depends_on = [ module.virtual_network ]
  source = "../../module/azurerm_subnet"
  subnet_detail = var.subnet_details
}

module "linux_virtual_machine" {
    depends_on = [ module.subnet ]
  source = "../../module/azurerm_linux_virtual_machine"
  vm_detail = var.vm_details
}

module "public_ip" {
    depends_on = [ module.resource_group ]
  source = "../../module/azurerm_public_ip"
  pip_detail = var.pip_details
}