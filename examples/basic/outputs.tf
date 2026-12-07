output "identity_id" {
  description = "Resource ID of the identity."
  value       = module.identity.id
}

output "principal_id" {
  description = "Object ID of the identity, for role assignments."
  value       = module.identity.principal_id
}
