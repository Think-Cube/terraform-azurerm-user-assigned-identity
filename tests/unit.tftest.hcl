mock_provider "azurerm" {}

variables {
  name                = "id-test-weu"
  resource_group_name = "rg-test-weu"
  location            = "westeurope"
}

run "defaults" {
  command = plan

  assert {
    condition     = azurerm_user_assigned_identity.this.name == "id-test-weu" && azurerm_user_assigned_identity.this.resource_group_name == "rg-test-weu"
    error_message = "The identity must use the given name and resource group."
  }

  assert {
    condition     = azurerm_user_assigned_identity.this.isolation_scope == null
    error_message = "The identity must keep the global scope by default."
  }

  assert {
    condition     = length(azurerm_federated_identity_credential.this) == 0 && length(azurerm_management_lock.this) == 0 && length(azurerm_role_assignment.this) == 0
    error_message = "No credential, lock or role assignment may be created by default."
  }
}

run "federated_identity_credentials" {
  command = plan

  variables {
    isolation_scope = "Regional"
    federated_identity_credentials = {
      github-production = {
        issuer  = "https://token.actions.githubusercontent.com"
        subject = "repo:Think-Cube/app:environment:production"
      }
      aks = {
        name     = "aks-app-weu"
        issuer   = "https://westeurope.oic.prod-aks.azure.com/00000000-0000-0000-0000-000000000000/00000000-0000-0000-0000-000000000000/"
        subject  = "system:serviceaccount:app:app"
        audience = "api://AzureADTokenExchange"
      }
    }
  }

  assert {
    condition     = azurerm_user_assigned_identity.this.isolation_scope == "Regional"
    error_message = "The isolation scope must be applied."
  }

  assert {
    condition     = azurerm_federated_identity_credential.this["github-production"].name == "github-production" && one(azurerm_federated_identity_credential.this["github-production"].audience) == "api://AzureADTokenExchange"
    error_message = "A credential must be named after its key and use the Entra ID audience by default."
  }

  assert {
    condition     = azurerm_federated_identity_credential.this["aks"].name == "aks-app-weu" && azurerm_federated_identity_credential.this["aks"].subject == "system:serviceaccount:app:app"
    error_message = "A credential must use the given name and subject."
  }
}

run "lock_and_role_assignments" {
  command = plan

  variables {
    lock = { kind = "ReadOnly", name = "lock-identity" }
    role_assignments = {
      operators = {
        role_definition_id_or_name = "Managed Identity Operator"
        principal_id               = "00000000-0000-0000-0000-000000000001"
        principal_type             = "Group"
      }
    }
  }

  assert {
    condition     = azurerm_management_lock.this[0].lock_level == "ReadOnly" && azurerm_management_lock.this[0].name == "lock-identity"
    error_message = "The lock must use the given kind and name."
  }

  assert {
    condition     = azurerm_role_assignment.this["operators"].role_definition_name == "Managed Identity Operator"
    error_message = "A role name must be passed as role_definition_name."
  }
}

run "rejects_invalid_name" {
  command = plan

  variables {
    name = "-starts-with-hyphen"
  }

  expect_failures = [var.name]
}

run "rejects_invalid_isolation_scope" {
  command = plan

  variables {
    isolation_scope = "Global"
  }

  expect_failures = [var.isolation_scope]
}

run "rejects_http_issuer" {
  command = plan

  variables {
    federated_identity_credentials = {
      insecure = {
        issuer  = "http://issuer.example.com"
        subject = "workload"
      }
    }
  }

  expect_failures = [var.federated_identity_credentials]
}

run "rejects_invalid_credential_name" {
  command = plan

  variables {
    federated_identity_credentials = {
      "x" = {
        issuer  = "https://token.actions.githubusercontent.com"
        subject = "repo:Think-Cube/app:ref:refs/heads/main"
      }
    }
  }

  expect_failures = [var.federated_identity_credentials]
}

run "rejects_invalid_lock" {
  command = plan

  variables {
    lock = { kind = "DoNotDelete" }
  }

  expect_failures = [var.lock]
}
