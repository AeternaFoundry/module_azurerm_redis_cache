variable "redis_caches" {
  description = <<EOT
Map of redis_caches, attributes below
Required:
    - capacity
    - family
    - location
    - name
    - resource_group_name
    - sku_name
Optional:
    - access_keys_authentication_enabled
    - minimum_tls_version
    - non_ssl_port_enabled
    - private_static_ip_address
    - public_network_access_enabled
    - redis_version
    - replicas_per_master
    - replicas_per_primary
    - shard_count
    - subnet_id
    - tags
    - tenant_settings
    - zones
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - patch_schedule (block):
        - day_of_week (required)
        - maintenance_window (optional)
        - start_hour_utc (optional)
    - redis_configuration (block):
        - active_directory_authentication_enabled (optional)
        - aof_backup_enabled (optional)
        - aof_storage_connection_string_0 (optional)
        - aof_storage_connection_string_1 (optional)
        - authentication_enabled (optional)
        - data_persistence_authentication_method (optional)
        - maxfragmentationmemory_reserved (optional)
        - maxmemory_delta (optional)
        - maxmemory_policy (optional)
        - maxmemory_reserved (optional)
        - notify_keyspace_events (optional)
        - rdb_backup_enabled (optional)
        - rdb_backup_frequency (optional)
        - rdb_backup_max_snapshot_count (optional)
        - rdb_storage_connection_string (optional)
        - storage_account_subscription_id (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    capacity                           = number
    family                             = string
    location                           = string
    name                               = string
    resource_group_name                = string
    sku_name                           = string
    access_keys_authentication_enabled = optional(bool)
    minimum_tls_version                = optional(string)
    non_ssl_port_enabled               = optional(bool)
    private_static_ip_address          = optional(string)
    public_network_access_enabled      = optional(bool)
    redis_version                      = optional(string)
    replicas_per_master                = optional(number)
    replicas_per_primary               = optional(number)
    shard_count                        = optional(number)
    subnet_id                          = optional(string)
    tags                               = optional(map(string))
    tenant_settings                    = optional(map(string))
    zones                              = optional(set(string))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    patch_schedule = optional(list(object({
      day_of_week        = string
      maintenance_window = optional(string)
      start_hour_utc     = optional(number)
    })))
    redis_configuration = optional(object({
      active_directory_authentication_enabled = optional(bool)
      aof_backup_enabled                      = optional(bool)
      aof_storage_connection_string_0         = optional(string)
      aof_storage_connection_string_1         = optional(string)
      authentication_enabled                  = optional(bool)
      data_persistence_authentication_method  = optional(string)
      maxfragmentationmemory_reserved         = optional(number)
      maxmemory_delta                         = optional(number)
      maxmemory_policy                        = optional(string)
      maxmemory_reserved                      = optional(number)
      notify_keyspace_events                  = optional(string)
      rdb_backup_enabled                      = optional(bool)
      rdb_backup_frequency                    = optional(number)
      rdb_backup_max_snapshot_count           = optional(number)
      rdb_storage_connection_string           = optional(string)
      storage_account_subscription_id         = optional(string)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        v.zones == null || (alltrue([for x in v.zones : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        contains(["C", "P"], v.family)
      )
    ])
    error_message = "must be one of: \"C\", \"P\""
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        contains(["Basic", "Premium", "Standard"], v.sku_name)
      )
    ])
    error_message = "must be one of: \"Basic\", \"Premium\", \"Standard\""
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        v.minimum_tls_version == null || (contains(["1.2"], v.minimum_tls_version))
      )
    ])
    error_message = "must be one of: \"1.2\""
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        v.subnet_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.subnet_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        v.redis_configuration == null || (v.redis_configuration.maxmemory_policy == null || (contains(["allkeys-lfu", "allkeys-lru", "allkeys-random", "noeviction", "volatile-lru", "volatile-lfu", "volatile-random", "volatile-ttl"], v.redis_configuration.maxmemory_policy)))
      )
    ])
    error_message = "must be one of: \"allkeys-lfu\", \"allkeys-lru\", \"allkeys-random\", \"noeviction\", \"volatile-lru\", \"volatile-lfu\", \"volatile-random\", \"volatile-ttl\""
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        v.redis_configuration == null || (v.redis_configuration.data_persistence_authentication_method == null || (contains(["SAS", "ManagedIdentity"], v.redis_configuration.data_persistence_authentication_method)))
      )
    ])
    error_message = "must be one of: \"SAS\", \"ManagedIdentity\""
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        v.redis_configuration == null || (v.redis_configuration.rdb_backup_frequency == null || (contains([15, 30, 60, 360, 720, 1440], v.redis_configuration.rdb_backup_frequency)))
      )
    ])
    error_message = "must be one of: 15, 30, 60, 360, 720, 1440"
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        v.redis_configuration == null || (v.redis_configuration.storage_account_subscription_id == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.redis_configuration.storage_account_subscription_id))))
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        v.patch_schedule == null || alltrue([for item in v.patch_schedule : (item.start_hour_utc == null || (item.start_hour_utc >= 0 && item.start_hour_utc <= 23))])
      )
    ])
    error_message = "must be between 0 and 23"
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        v.replicas_per_master == null || (v.replicas_per_master >= 1 && v.replicas_per_master <= 3)
      )
    ])
    error_message = "must be between 1 and 3"
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        v.replicas_per_primary == null || (v.replicas_per_primary >= 1 && v.replicas_per_primary <= 3)
      )
    ])
    error_message = "must be between 1 and 3"
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        v.redis_version == null || (contains(["4", "6"], v.redis_version))
      )
    ])
    error_message = "must be one of: \"4\", \"6\""
  }
  validation {
    condition = alltrue([
      for k, v in var.redis_caches : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 5 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

