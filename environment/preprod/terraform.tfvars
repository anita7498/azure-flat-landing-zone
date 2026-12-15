resource_group = {
  rg1 = {
    name     = "rg-preprod-centind"
    location = "Central India"
  }
}

vnet_details = {
  vnet = {
    name                = "proprod-vnet"
    location            = "Canada Central"
    resource_group_name = "rg-preprod-centind"
    address_space       = ["10.123.0.0/22"]
  }
}

subnet_details = {
  frontend-snet = {
    name                 = "frontend-subnet"
    resource_group_name  = "rg-preprod-centind"
    virtual_network_name = "proprod-vnet"
    address_prefixes     = ["10.123.0.0/24"]
  }

  backend-snet = {
    name                 = "backend-subnet"
    resource_group_name  = "rg-preprod-centind"
    virtual_network_name = "proprod-vnet"
    address_prefixes     = ["10.123.1.0/24"]
  }
  # database-snet = {
  #   name                 = "database-subnet"
  #   resource_group_name  = "rg-preprod-centind"
  #   virtual_network_name = "proprod-vnet"
  #   address_prefixes     = ["10.123.2.0/24"]
  # }
}

vm_details = {
  frontend-vm = {
    name                 = "frontend-vm"
    resource_group_name  = "rg-preprod-centind"
    virtual_network_name = "proprod-vnet"
    subnet_name          = "frontend-subnet"
    location             = "Canada Central"
    size                 = "Standard_D2als_v7"
    admin_username       = "adminuser"
    admin_password       = "PASSWORD"
    nic_name             = "frontend-nic"
    pip_name             = "frontend-pip"
    security_rules = {
    http =  {
        name                   = "Allow-HTTP"
        priority               = 100
        destination_port_range = "80"
        source_address_prefix  = "*"
      }
    https = {
        name                   = "Allow-HTTPS"
        priority               = 110
        destination_port_range = "443"
        source_address_prefix  = "*"
      }
    ssh =  {
        name                   = "Allow-SSH"
        priority               = 120
        destination_port_range = "22"
        source_address_prefix  = "*"
      }
    }
  }

  backend-vm = {
    name                 = "backend-vm"
    resource_group_name  = "rg-preprod-centind"
    virtual_network_name = "proprod-vnet"
    subnet_name          = "backend-subnet"
    location             = "Canada Central"
    size                 = "Standard_D2als_v7"
    admin_username       = "adminuser"
    admin_password       = "PASSWORD"
    nic_name             = "backend-nic"
    pip_name             = "backend-pip"
    security_rules = {
    api =  {
        name                       = "Allow-API"
        priority                   = 100
        destination_port_range     = "8000"
        source_address_prefix      = "10.123.0.0/22"
      }
     ssh = {
        name                   = "Allow-SSH"
        priority               = 120
        destination_port_range = "22"
        source_address_prefix  = "*"
      }
    }
  }

#   database-vm = {
#     name                 = "database-vm"
#     resource_group_name  = "rg-preprod-centind"
#     virtual_network_name = "proprod-vnet"
#     subnet_name          = "backend-subnet"
#     location             = "Canada Central"
#     size                 = "Standard_D2als_v7"
#     admin_username       = "adminuser"
#     admin_password       = "PASSWORD"
#     nic_name             = "database-nic"
#     pip_name             = "database-pip"
#     security_rules = {
#     pgdb =  {
#         name                       = "Allow-PostgreSQL"
#         priority                   = 100
#         destination_port_range     = "5432"
#         source_address_prefix      = "10.123.0.0/22"
#       }
#      ssh = {
#         name                   = "Allow-SSH"
#         priority               = 120
#         destination_port_range = "22"
#         source_address_prefix  = "*"
#       }
#     }
#   }
}

pip_details = {
  frontend-pip = {
    name                = "frontend-pip"
    resource_group_name = "rg-preprod-centind"
    location            = "Canada Central"
    allocation_method   = "Static"
  }

  backend-pip = {
    name                = "backend-pip"
    resource_group_name = "rg-preprod-centind"
    location            = "Canada Central"
    allocation_method   = "Static"
  }

  # database-pip = {
  #   name                = "database-pip"
  #   resource_group_name = "rg-preprod-centind"
  #   location            = "Canada Central"
  #   allocation_method   = "Static"
  # }
}
