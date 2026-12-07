output "client_id" {
  description = "Value for AZURE_CLIENT_ID in the GitHub environment."
  value       = module.identity.client_id
}

output "tenant_id" {
  description = "Value for AZURE_TENANT_ID in the GitHub environment."
  value       = module.identity.tenant_id
}
