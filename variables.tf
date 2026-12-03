variable "databricks_workspaces" {
  description = <<EOT
Map of databricks_workspaces, attributes below
Required:
    - location
    - name
    - resource_group_name
    - sku
Optional:
    - access_connector_id
    - customer_managed_key_enabled
    - default_storage_firewall_enabled
    - infrastructure_encryption_enabled
    - load_balancer_backend_address_pool_id
    - managed_disk_cmk_key_vault_id
    - managed_disk_cmk_key_vault_key_id
    - managed_disk_cmk_rotation_to_latest_version_enabled
    - managed_resource_group_name
    - managed_services_cmk_key_vault_id
    - managed_services_cmk_key_vault_key_id
    - network_security_group_rules_required
    - public_network_access_enabled
    - tags
    - custom_parameters (block):
        - machine_learning_workspace_id (optional)
        - nat_gateway_name (optional)
        - no_public_ip (optional)
        - private_subnet_name (optional)
        - private_subnet_network_security_group_association_id (optional)
        - public_ip_name (optional)
        - public_subnet_name (optional)
        - public_subnet_network_security_group_association_id (optional)
        - storage_account_name (optional)
        - storage_account_sku_name (optional)
        - virtual_network_id (optional)
        - vnet_address_prefix (optional)
    - enhanced_security_compliance (block):
        - automatic_cluster_update_enabled (optional)
        - compliance_security_profile_enabled (optional)
        - compliance_security_profile_standards (optional)
        - enhanced_security_monitoring_enabled (optional)
EOT

  type = map(object({
    location                                            = string
    name                                                = string
    resource_group_name                                 = string
    sku                                                 = string
    network_security_group_rules_required               = optional(string)
    managed_services_cmk_key_vault_key_id               = optional(string)
    managed_services_cmk_key_vault_id                   = optional(string)
    managed_resource_group_name                         = optional(string)
    managed_disk_cmk_rotation_to_latest_version_enabled = optional(bool)
    managed_disk_cmk_key_vault_key_id                   = optional(string)
    load_balancer_backend_address_pool_id               = optional(string)
    public_network_access_enabled                       = optional(bool)
    infrastructure_encryption_enabled                   = optional(bool)
    default_storage_firewall_enabled                    = optional(bool)
    customer_managed_key_enabled                        = optional(bool)
    access_connector_id                                 = optional(string)
    managed_disk_cmk_key_vault_id                       = optional(string)
    tags                                                = optional(map(string))
    custom_parameters = optional(object({
      machine_learning_workspace_id                        = optional(string)
      nat_gateway_name                                     = optional(string)
      no_public_ip                                         = optional(bool)
      private_subnet_name                                  = optional(string)
      private_subnet_network_security_group_association_id = optional(string)
      public_ip_name                                       = optional(string)
      public_subnet_name                                   = optional(string)
      public_subnet_network_security_group_association_id  = optional(string)
      storage_account_name                                 = optional(string)
      storage_account_sku_name                             = optional(string)
      virtual_network_id                                   = optional(string)
      vnet_address_prefix                                  = optional(string)
    }))
    enhanced_security_compliance = optional(object({
      automatic_cluster_update_enabled      = optional(bool)
      compliance_security_profile_enabled   = optional(bool)
      compliance_security_profile_standards = optional(set(string))
      enhanced_security_monitoring_enabled  = optional(bool)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.databricks_workspaces : (
        (length(v.name) >= 3 && length(v.name) <= 64) && (can(regex("^[a-zA-Z0-9_-]*$", v.name)))
      )
    ])
    error_message = "all of: must be between 3 and 64 characters; can contain only alphanumeric characters, underscores, and hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.databricks_workspaces : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.databricks_workspaces : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.databricks_workspaces : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.databricks_workspaces : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.databricks_workspaces : (
        contains(["standard", "premium", "trial"], v.sku)
      )
    ])
    error_message = "must be one of: standard, premium, trial"
  }
  validation {
    condition = alltrue([
      for k, v in var.databricks_workspaces : (
        v.managed_resource_group_name == null || (length(v.managed_resource_group_name) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.databricks_workspaces : (
        v.network_security_group_rules_required == null || (contains(["AllRules", "NoAzureDatabricksRules", "NoAzureServiceRules"], v.network_security_group_rules_required))
      )
    ])
    error_message = "must be one of: AllRules, NoAzureDatabricksRules, NoAzureServiceRules"
  }
  validation {
    condition = alltrue([
      for k, v in var.databricks_workspaces : (
        v.custom_parameters == null || (v.custom_parameters.storage_account_name == null || (can(regex("\\A([a-z0-9]{3,24})\\z", v.custom_parameters.storage_account_name))))
      )
    ])
    error_message = "can only consist of lowercase letters and numbers, and must be between 3 and 24 characters long"
  }
  validation {
    condition = alltrue([
      for k, v in var.databricks_workspaces : (
        v.enhanced_security_compliance == null || (v.enhanced_security_compliance.compliance_security_profile_standards == null || (alltrue([for x in v.enhanced_security_compliance.compliance_security_profile_standards : contains(["HIPAA", "PCI_DSS", "FEDRAMP_MODERATE", "IRAP_PROTECTED", "FEDRAMP_HIGH", "FEDRAMP_IL5", "ITAR_EAR", "CYBER_ESSENTIAL_PLUS", "CANADA_PROTECTED_B", "ISMAP", "HITRUST", "K_FSI", "GERMANY_C5", "GERMANY_TISAX"], x)])))
      )
    ])
    error_message = "must be one of: HIPAA, PCI_DSS, FEDRAMP_MODERATE, IRAP_PROTECTED, FEDRAMP_HIGH, FEDRAMP_IL5, ITAR_EAR, CYBER_ESSENTIAL_PLUS, CANADA_PROTECTED_B, ISMAP, HITRUST, K_FSI, GERMANY_C5, GERMANY_TISAX"
  }
  validation {
    condition = alltrue([
      for k, v in var.databricks_workspaces : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 18 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

