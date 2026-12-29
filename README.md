# Subnet–NSG Association Module

<p align="center">
  <a href="https://github.com/">
    <img src="https://img.shields.io/badge/GitHub-View%20Repository-181717?logo=github&logoColor=white" alt="GitHub repository">
  </a>
  <img src="https://img.shields.io/badge/Terraform-%3E%3D1.5-7B42BC?logo=terraform&logoColor=white" alt="Terraform">
  <img src="https://img.shields.io/badge/Azure-AzureRM-0078D4?logo=microsoftazure&logoColor=white" alt="Azure">
</p>


Associates an existing Azure Network Security Group with an existing Subnet. This module uses Terraform data sources to look up resource IDs.

## Inputs

| Name | Type | Required | Description |
|---|---|---:|---|
| `subnet_nsg_associations` | `map(object)` | Yes | Association configurations |
| `subnet_name` | `string` | Yes | Existing Subnet name |
| `virtual_network_name` | `string` | Yes | Parent VNet name |
| `resource_group_name` | `string` | Yes | Resource Group name |
| `nsg_name` | `string` | Yes | Existing NSG name |

## Example input

```hcl
subnet_nsg_associations = {
  frontend = {
    subnet_name          = "snet-frontend"
    virtual_network_name = "vnet-dev"
    resource_group_name  = "rg-dev"
    nsg_name             = "nsg-frontend"
  }

  backend = {
    subnet_name          = "snet-backend"
    virtual_network_name = "vnet-dev"
    resource_group_name  = "rg-dev"
    nsg_name             = "nsg-backend"
  }
}
```

## Data source lookups

```hcl
data "azurerm_subnet" "subnet" {
  for_each = var.subnet_nsg_associations

  name                 = each.value.subnet_name
  virtual_network_name = each.value.virtual_network_name
  resource_group_name  = each.value.resource_group_name
}

data "azurerm_network_security_group" "nsg" {
  for_each = var.subnet_nsg_associations

  name                = each.value.nsg_name
  resource_group_name = each.value.resource_group_name
}
```

## Association resource

```hcl
resource "azurerm_subnet_network_security_group_association" "association" {
  for_each = var.subnet_nsg_associations

  subnet_id = data.azurerm_subnet.subnet[each.key].id

  network_security_group_id = data.azurerm_network_security_group.nsg[each.key].id
}
```

## Root module call

```hcl
module "nsg_association" {
  source = "../../modules/nsg-association" (or) source    = "git::https://github.com/SukhjiwanSinghAulakh/Subnet-and-NSG-association-configuration.git"

  subnet_nsg_associations = var.subnet_nsg_associations

  depends_on = [
    module.subnet,
    module.nsg
  ]
}
```

## How it works

1. The Subnet data source reads the existing Subnet and returns its Azure resource ID.
2. The NSG data source reads the existing NSG and returns its Azure resource ID.
3. The association resource uses both IDs to associate the NSG with the Subnet.
4. `for_each` supports multiple Subnet/NSG associations.

## Important

- Data sources read resources; they do not create them.
- The Subnet and NSG must exist before Terraform performs these lookups.
- A Subnet can have only one NSG association at a time.
- If the Subnet or NSG is created in the same Terraform run, use module outputs for IDs instead of looking them up with data sources.
- The association resource example intentionally omits a `timeouts` block; confirm support in the AzureRM provider version before adding one.

## Run

```bash
terraform init (or) terraform init -upgrade
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```
