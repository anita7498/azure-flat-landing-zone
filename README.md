# Azure Flat Landing Zone

This repository contains a Terraform configuration for deploying a small Azure network and Linux VM environment. The configuration is split into reusable modules and environment-specific root configurations. The `preprod` environment currently contains the deployment inputs; `prod` is a placeholder and needs its own variables and module configuration before it can be deployed.

## What it creates

The configured pre-production environment can create:

- A resource group
- A virtual network and subnets
- Static public IP addresses
- Network interfaces and Ubuntu 24.04 Linux virtual machines
- A network security group per VM, with inbound TCP rules from that VM's configuration
- An association between each VM network interface and its network security group

The current preprod values define frontend and backend VMs. The VM image, disk settings, and several network settings are currently specified in the Linux VM module.

## Repository layout

```text
environment/
  preprod/                       # Pre-production root configuration and input values
  prod/                          # Production placeholder
module/
  azurerm_resource_group/
  azurerm_virtual_network/
  azurerm_subnet/
  azurerm_public_ip/
  azurerm_linux_virtual_machine/ # NIC, VM, NSG, and NSG association
```

Each environment is a Terraform root module. It passes its input maps to the reusable child modules under `module/`.

## Terraform blocks and how they fit together

- **`terraform` block** — declares the required AzureRM provider; this project pins it to `hashicorp/azurerm` version `5.16.0`.
- **`provider` block** — configures AzureRM with `features {}`. Authenticate to Azure before running Terraform (for example, with `az login`).
- **`variable` blocks** — define the environment inputs. Resource details are typed as `map(any)` and passed to child modules.
- **`module` blocks** — connect each environment to a reusable module. The preprod root configuration calls the resource group, virtual network, subnet, Linux VM, and public IP modules. Its `depends_on` settings express the intended creation order.
- **`resource` blocks** — declare the Azure resources managed by Terraform, including the resource group, network, subnet, IP, NIC, VM, NSG, and NIC/NSG association.
- **`data` blocks** — look up existing subnet and public IP resources by name for each VM. The VM configuration references the results when configuring its NIC.
- **`for_each`** — appears on resource and data blocks to create one instance for every entry in an input map. Terraform exposes the map key as `each.key` and the entry as `each.value`.
- **`dynamic` block** — used for the VM module's nested `security_rule` blocks. Unlike `for_each` on a resource, a dynamic block generates repeated nested blocks inside one resource.

### How the dynamic security rules work

Each item in a VM's `security_rules` map becomes one nested `security_rule` block in that VM's network security group:

1. `for_each = each.value.security_rules` iterates through the rules belonging to the current VM.
2. `iterator = rule` names the current rule object `rule` (the default iterator name would be `security_rule`).
3. The `content` block maps fields such as `rule.value.name`, `priority`, `destination_port_range`, and `source_address_prefix` into an Azure NSG rule.

Add, change, or remove entries in a VM's `security_rules` map to adjust its generated rules. The module currently fixes each rule's direction to inbound, access to allow, protocol to TCP, source port to `*`, and destination address to `*`; only the fields read from each rule entry vary.

The outer `for_each` on the NSG creates one NSG per VM. The inner dynamic block then creates that VM's configured number of rules. These are separate iterations at different levels.

The VM map keys also connect related objects: each VM looks up a subnet and public IP using names in its entry, while the NIC and VM resources use the same VM key to reference each other. Keep each VM's `subnet_name` and `pip_name` aligned with the corresponding configured resources.

## Deploying preprod

Prerequisites: Terraform CLI, an Azure subscription, and Azure credentials with permission to create the resources.

Run the following commands from the repository root in PowerShell:

```powershell
Set-Location .\environment\preprod
az login
terraform init
terraform validate
terraform plan
terraform apply
```

Terraform automatically loads `terraform.tfvars` from the current directory. Review the plan before applying. To remove the resources managed by this environment, run `terraform destroy` from the same directory and review its plan before confirming.

The provider configuration uses Terraform's default local state backend. Keep the state file safe: it can contain sensitive values and is required to manage or destroy the deployed resources. For team or production use, configure a secured remote backend and state locking.

## Configuration and security notes

- Edit the maps in `environment/preprod/terraform.tfvars` to change the resource instances and their properties. In general, adding a map entry adds an instance and removing one plans its destruction.
- Do not put real passwords, keys, or other secrets in version control. The VM module currently uses password authentication, and `admin_password` is supplied as an environment input; use a secure secret-management approach and consider SSH-based authentication for real deployments.
- Confirm resource group, virtual network, subnet, VM, and public IP locations and names agree. The current sample has location values in more than one place.
- The sample SSH rules allow traffic from `*`. Restrict SSH source ranges before deploying into a reachable environment.
- `environment/prod` does not yet have the complete inputs and module calls used by preprod. Populate and validate it separately before using it.
