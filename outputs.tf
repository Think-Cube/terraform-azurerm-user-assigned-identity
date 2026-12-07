output "id" {
  description = "Resource ID of the identity, for the `identity` blocks of other resources."
  value       = azurerm_user_assigned_identity.this.id
}

output "name" {
  description = "Name of the identity."
  value       = azurerm_user_assigned_identity.this.name
}

output "principal_id" {
  description = "Object ID of the identity's service principal, for role assignments."
  value       = azurerm_user_assigned_identity.this.principal_id
}

output "client_id" {
  description = "Client ID of the identity, for workloads that sign in as it, such as `AZURE_CLIENT_ID` in GitHub Actions or a Kubernetes service account annotation."
  value       = azurerm_user_assigned_identity.this.client_id
}

output "tenant_id" {
  description = "ID of the Microsoft Entra tenant of the identity."
  value       = azurerm_user_assigned_identity.this.tenant_id
}

output "resource" {
  description = "The whole `azurerm_user_assigned_identity` resource, for attributes without a dedicated output."
  value       = azurerm_user_assigned_identity.this
}

output "federated_identity_credential_ids" {
  description = "IDs of the federated identity credentials, by the keys of `federated_identity_credentials`."
  value       = { for key, credential in azurerm_federated_identity_credential.this : key => credential.id }
}

output "role_assignment_ids" {
  description = "IDs of the role assignments, by the keys of `role_assignments`."
  value       = { for key, assignment in azurerm_role_assignment.this : key => assignment.id }
}
