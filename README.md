# terraform-azurerm-user-assigned-identity

[![CI](https://github.com/Think-Cube/terraform-azurerm-user-assigned-identity/actions/workflows/module.yml/badge.svg)](https://github.com/Think-Cube/terraform-azurerm-user-assigned-identity/actions/workflows/module.yml)
[![Release](https://img.shields.io/github/v/release/Think-Cube/terraform-azurerm-user-assigned-identity)](https://github.com/Think-Cube/terraform-azurerm-user-assigned-identity/releases)
[![License](https://img.shields.io/github/license/Think-Cube/terraform-azurerm-user-assigned-identity)](LICENSE)

Terraform module for an Azure user-assigned managed identity, with optional federated identity credentials, management lock and role assignments.

Applications on Azure use the identity to reach other services without secrets. With federated identity credentials, workloads outside Azure can sign in as it too, such as GitHub Actions or pods in Kubernetes.

## Usage

```hcl
module "identity" {
  source = "git::https://github.com/Think-Cube/terraform-azurerm-user-assigned-identity.git?ref=v1.0.0"

  name                = "id-app-prod-weu"
  resource_group_name = "rg-app-prod-weu"
  location            = "westeurope"
}
```

Pin `ref` to a release tag. Dependabot's `terraform` ecosystem proposes new releases of modules sourced this way.

The module does not configure the `azurerm` provider; configure it in your root module.

Give the identity access with `role_assignments` on the resources it uses, such as the resource group module's, with `principal_id` as the principal. The module's own `role_assignments` grant access to the identity itself, for example `Managed Identity Operator` for a team that attaches it to resources.

### Sign in from GitHub Actions without secrets

```hcl
  federated_identity_credentials = {
    github-production = {
      issuer  = "https://token.actions.githubusercontent.com"
      subject = "repo:Think-Cube/app:environment:production"
    }
  }
```

Set the `client_id` and `tenant_id` outputs, and the subscription ID, as `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` and `AZURE_SUBSCRIPTION_ID` in the GitHub environment, and sign in with `azure/login` and `permissions: id-token: write`. The subject must match the job exactly: `environment:<name>` for jobs in an environment, `ref:refs/heads/<branch>` for a branch, `pull_request` for pull requests.

### Kubernetes workload identity

Use the OIDC issuer URL of the AKS cluster as `issuer` and `system:serviceaccount:<namespace>:<service account>` as `subject`, then annotate the service account with `azure.workload.identity/client-id` set to `client_id`.

An identity takes at most 20 federated identity credentials.

More in [examples](examples):

- [basic](examples/basic): an identity with the defaults.
- [github-actions](examples/github-actions): an identity for deployments from a GitHub environment, with Contributor on one resource group.

## Development

The module is tested with `terraform test` against a mocked `azurerm` provider, so no Azure subscription is needed:

```bash
terraform fmt -recursive
terraform init -backend=false
terraform test
terraform-docs .
```

Pull requests also run TFLint with the azurerm ruleset, a Trivy misconfiguration scan and the tests on the oldest and newest supported Terraform versions.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| terraform | >= 1.14 |
| azurerm | >= 5.0, < 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| azurerm | >= 5.0, < 6.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_federated_identity_credential.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/federated_identity_credential) | resource |
| [azurerm_management_lock.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/management_lock) | resource |
| [azurerm_role_assignment.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_user_assigned_identity.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| location | Azure region of the identity, such as `westeurope`. | `string` | n/a | yes |
| name | Name of the user-assigned identity. Changing it creates a new identity. | `string` | n/a | yes |
| resource_group_name | Name of the resource group to create the identity in. | `string` | n/a | yes |
| federated_identity_credentials | Federated identity credentials that let external workloads sign in as the identity without secrets, keyed by any name that stays stable:<br/>- `name`: credential name; defaults to the key.<br/>- `issuer`: OIDC issuer, such as `https://token.actions.githubusercontent.com` for GitHub Actions or the OIDC issuer URL of an AKS cluster.<br/>- `subject`: workload the token must belong to, such as `repo:Think-Cube/app:environment:production` or `system:serviceaccount:<namespace>:<service account>`.<br/>- `audience`: defaults to `api://AzureADTokenExchange`. | <pre>map(object({<br/>    name     = optional(string)<br/>    issuer   = string<br/>    subject  = string<br/>    audience = optional(string, "api://AzureADTokenExchange")<br/>  }))</pre> | `{}` | no |
| isolation_scope | `Regional` keeps the identity's data in its region, for data residency requirements; `null` for the default global scope. Changing it creates a new identity. | `string` | `null` | no |
| lock | Management lock on the identity:<br/>- `kind`: `CanNotDelete` or `ReadOnly`.<br/>- `name`: lock name; defaults to `lock-<kind>`.<br/>- `notes`: why the lock exists. | <pre>object({<br/>    kind  = string<br/>    name  = optional(string)<br/>    notes = optional(string)<br/>  })</pre> | `null` | no |
| role_assignments | Role assignments on the identity, keyed by any name that stays stable:<br/>- `role_definition_id_or_name`: built-in role name such as `Reader`, or a role definition ID starting with `/`.<br/>- `principal_id`: object ID of the user, group, service principal or managed identity.<br/>- `principal_type`: `User`, `Group` or `ServicePrincipal`. Set it for principals created in the same run to avoid replication delays.<br/>- `description`, `condition`, `condition_version`: optional description and ABAC condition.<br/>- `skip_service_principal_aad_check`: skip the Entra ID check for a service principal created in the same run.<br/>- `delegated_managed_identity_resource_id`: managed identity for cross-tenant scenarios. | <pre>map(object({<br/>    role_definition_id_or_name             = string<br/>    principal_id                           = string<br/>    principal_type                         = optional(string)<br/>    description                            = optional(string)<br/>    condition                              = optional(string)<br/>    condition_version                      = optional(string)<br/>    skip_service_principal_aad_check       = optional(bool, false)<br/>    delegated_managed_identity_resource_id = optional(string)<br/>  }))</pre> | `{}` | no |
| tags | Tags assigned to the identity. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| client_id | Client ID of the identity, for workloads that sign in as it, such as `AZURE_CLIENT_ID` in GitHub Actions or a Kubernetes service account annotation. |
| federated_identity_credential_ids | IDs of the federated identity credentials, by the keys of `federated_identity_credentials`. |
| id | Resource ID of the identity, for the `identity` blocks of other resources. |
| name | Name of the identity. |
| principal_id | Object ID of the identity's service principal, for role assignments. |
| resource | The whole `azurerm_user_assigned_identity` resource, for attributes without a dedicated output. |
| role_assignment_ids | IDs of the role assignments, by the keys of `role_assignments`. |
| tenant_id | ID of the Microsoft Entra tenant of the identity. |
<!-- END_TF_DOCS -->

## License

This project is licensed under the [MIT License](LICENSE).
