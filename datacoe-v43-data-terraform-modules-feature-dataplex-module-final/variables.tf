# ===============================================================================
# DATAPLEX DATA MANAGEMENT MODULE - VARIABLES
# ===============================================================================
# Clear capability-based variables for comprehensive data management
# ===============================================================================

# ===== CORE CONFIGURATION =====

variable "project_id" {
  description = "GCP project ID where Dataplex resources will be created"
  type        = string
  validation {
    condition     = length(var.project_id) > 0
    error_message = "Project ID must not be empty."
  }
}

variable "location" {
  description = "GCP region for Dataplex resources (e.g., us-central1, asia-southeast1)"
  type        = string
  default     = "us-central1"
  validation {
    condition = contains([
      "us-central1", "us-east1", "us-east4", "us-west1", "us-west2", "us-west3", "us-west4",
      "europe-north1", "europe-west1", "europe-west2", "europe-west3", "europe-west4", "europe-west6",
      "asia-east1", "asia-east2", "asia-northeast1", "asia-northeast2", "asia-northeast3",
      "asia-south1", "asia-southeast1", "asia-southeast2", "australia-southeast1"
    ], var.location)
    error_message = "Location must be a valid Google Cloud region."
  }
}

variable "global_labels" {
  description = "Global labels applied to all resources"
  type        = map(string)
  default     = {}
}

# ===== CAPABILITY ENABLEMENT =====

variable "enable_data_lake" {
  description = "Enable creation of Dataplex Lake foundation"
  type        = bool
  default     = true
}

variable "enable_data_zones" {
  description = "Enable creation of Dataplex Zones for data organization"
  type        = bool
  default     = true
}

variable "enable_governance_policies" {
  description = "Enable data governance policies and compliance metadata"
  type        = bool
  default     = true
}

variable "enable_metadata_catalog" {
  description = "Enable metadata catalog for data discovery and profiling"
  type        = bool
  default     = false
}

variable "enable_data_quality" {
  description = "Enable data quality validation and monitoring"
  type        = bool
  default     = false
}

# ===== DATA LAKE CONFIGURATION =====

variable "lake_config" {
  description = "Configuration for the Dataplex Lake foundation"
  type = object({
    name         = string
    display_name = optional(string)
    description  = optional(string)
    labels       = optional(map(string), {})
  })
  
  validation {
    condition     = can(regex("^[a-z]([a-z0-9-]*[a-z0-9])?$", var.lake_config.name))
    error_message = "Lake name must start with a letter, contain only lowercase letters, numbers, and hyphens, and end with a letter or number."
  }
}

# ===== DATA ZONES CONFIGURATION =====

variable "zones_config" {
  description = "Configuration for Dataplex Zones (data organization areas)"
  type = map(object({
    type         = string # RAW or CURATED
    display_name = optional(string)
    description  = optional(string)
    labels       = optional(map(string), {})

    # Data discovery settings
    discovery = object({
      enabled          = optional(bool, true)
      schedule         = optional(string, "0 */8 * * *") # Every 8 hours
      include_patterns = optional(list(string), [])
      exclude_patterns = optional(list(string), [])

      csv_options = optional(object({
        header_rows            = optional(number, 1)
        delimiter              = optional(string, ",")
        encoding               = optional(string, "UTF-8")
        disable_type_inference = optional(bool, false)
      }), {})

      json_options = optional(object({
        encoding               = optional(string, "UTF-8")
        disable_type_inference = optional(bool, false)
      }), {})
    })

    # Resource specification
    resource_spec = object({
      location_type = optional(string, "MULTI_REGION") # SINGLE_REGION or MULTI_REGION
    })
  }))
  default = {}
}

# ===== GOVERNANCE CONFIGURATION =====

variable "governance_config" {
  description = "Data governance policies and compliance configuration"
  type = object({
    policies = optional(map(object({
      display_name      = string
      description       = string
      labels           = optional(map(string), {})
      metadata_template = object({
        name         = string
        type         = string
        recordFields = list(object({
          name        = string
          type        = string
          index       = number
          annotations = optional(object({
            displayName = optional(string)
            description = optional(string)
          }), {})
          constraints = optional(object({
            required = optional(bool, false)
          }), {})
          enumValues = optional(list(object({
            index = number
            name  = string
          })), [])
        }))
      })
    })), {})
  })
  default = {}
}

# ===== METADATA CATALOG CONFIGURATION =====

variable "catalog_config" {
  description = "Metadata catalog configuration for data discovery"
  type = object({
    entry_types = optional(map(object({
      display_name = string
      description  = string
      labels       = optional(map(string), {})
    })), {})

    entry_groups = optional(map(object({
      display_name = string
      description  = string
      labels       = optional(map(string), {})
    })), {})

    entries = optional(map(object({
      entry_id         = string
      entry_type_key   = string  # References entry_types map
      labels           = optional(map(string), {})
    })), {})
  })
  default = {}
}

# ===== DATA QUALITY CONFIGURATION =====

variable "quality_config" {
  description = "Data quality validation and monitoring configuration"
  type = object({
    rules = optional(map(object({
      display_name      = string
      description       = string
      labels           = optional(map(string), {})
      metadata_template = object({
        name         = string
        type         = string
        recordFields = list(object({
          name        = string
          type        = string
          index       = number
          annotations = optional(object({
            displayName = optional(string)
            description = optional(string)
          }), {})
          constraints = optional(object({
            required = optional(bool, false)
          }), {})
          enumValues = optional(list(object({
            index = number
            name  = string
          })), [])
        }))
      })
    })), {})
  })
  default = {}
}

# ===== OPERATIONAL CONFIGURATION =====

variable "timeouts" {
  description = "Timeout configuration for resource operations"
  type = object({
    create = optional(string, "20m")
    update = optional(string, "15m")
    delete = optional(string, "20m")
  })
  default = {}
}
