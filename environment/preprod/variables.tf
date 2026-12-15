variable "resource_group" {
  description = "Resource Group Detail"
  type = map(any)
}

variable "vnet_details" {
  description = "Virtual Network Detail"
  type = map(any)
}

variable "subnet_details" {
  description = "Subnet Detail"
  type = map(any)
}

variable "vm_details" {
  description = "Virtual Machine Detail"
  type = map(any)
}

variable "pip_details" {
  description = "Public IP Detail"
  type = map(any)
}