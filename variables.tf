variable "name" {
  description = "Name of the user-assigned identity. Changing it creates a new identity."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9][-a-zA-Z0-9_]{2,127}$", var.name))
    error_message = "The name must be 3-128 letters, digits, hyphens or underscores, starting with a letter or digit."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group to create the identity in."
  type        = string
  nullable    = false
}

variable "location" {
  description = "Azure region of the identity, such as `westeurope`."
  type        = string
  nullable    = false
}

variable "tags" {
  description = "Tags assigned to the identity."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "isolation_scope" {
  description = "`Regional` keeps the identity's data in its region, for data residency requirements; `null` for the default global scope. Changing it creates a new identity."
  type        = string
  default     = null

  validation {
    condition     = var.isolation_scope == null || var.isolation_scope == "Regional"
    error_message = "isolation_scope must be Regional or null."
  }
}

variable "federated_identity_credentials" {
  description = <<-EOT
    Federated identity credentials that let external workloads sign in as the identity without secrets, keyed by any name that stays stable:
    - `name`: credential name; defaults to the key.
    - `issuer`: OIDC issuer, such as `https://token.actions.githubusercontent.com` for GitHub Actions or the OIDC issuer URL of an AKS cluster.
    - `subject`: workload the token must belong to, such as `repo:Think-Cube/app:environment:production` or `system:serviceaccount:<namespace>:<service account>`.
    - `audience`: defaults to `api://AzureADTokenExchange`.
  EOT
  type = map(object({
    name     = optional(string)
    issuer   = string
    subject  = string
    audience = optional(string, "api://AzureADTokenExchange")
  }))
  default  = {}
  nullable = false

  validation {
    condition     = length(var.federated_identity_credentials) <= 20
    error_message = "An identity takes at most 20 federated identity credentials."
  }

  validation {
    condition = alltrue([
      for key, credential in var.federated_identity_credentials :
      can(regex("^[a-zA-Z0-9][-a-zA-Z0-9_]{2,119}$", coalesce(credential.name, key)))
    ])
    error_message = "A credential name must be 3-120 letters, digits, hyphens or underscores, starting with a letter or digit."
  }

  validation {
    condition     = alltrue([for credential in values(var.federated_identity_credentials) : startswith(credential.issuer, "https://")])
    error_message = "A credential issuer must be an https:// URL."
  }
}

variable "lock" {
  description = <<-EOT
    Management lock on the identity:
    - `kind`: `CanNotDelete` or `ReadOnly`.
    - `name`: lock name; defaults to `lock-<kind>`.
    - `notes`: why the lock exists.
  EOT
  type = object({
    kind  = string
    name  = optional(string)
    notes = optional(string)
  })
  default = null

  validation {
    condition     = var.lock == null || contains(["CanNotDelete", "ReadOnly"], try(var.lock.kind, ""))
    error_message = "lock.kind must be CanNotDelete or ReadOnly."
  }
}

variable "role_assignments" {
  description = <<-EOT
    Role assignments on the identity, keyed by any name that stays stable:
    - `role_definition_id_or_name`: built-in role name such as `Reader`, or a role definition ID starting with `/`.
    - `principal_id`: object ID of the user, group, service principal or managed identity.
    - `principal_type`: `User`, `Group` or `ServicePrincipal`. Set it for principals created in the same run to avoid replication delays.
    - `description`, `condition`, `condition_version`: optional description and ABAC condition.
    - `skip_service_principal_aad_check`: skip the Entra ID check for a service principal created in the same run.
    - `delegated_managed_identity_resource_id`: managed identity for cross-tenant scenarios.
  EOT
  type = map(object({
    role_definition_id_or_name             = string
    principal_id                           = string
    principal_type                         = optional(string)
    description                            = optional(string)
    condition                              = optional(string)
    condition_version                      = optional(string)
    skip_service_principal_aad_check       = optional(bool, false)
    delegated_managed_identity_resource_id = optional(string)
  }))
  default  = {}
  nullable = false

  validation {
    condition = alltrue([
      for assignment in values(var.role_assignments) :
      assignment.principal_type == null || contains(["User", "Group", "ServicePrincipal"], coalesce(assignment.principal_type, "-"))
    ])
    error_message = "principal_type must be User, Group or ServicePrincipal."
  }
}
