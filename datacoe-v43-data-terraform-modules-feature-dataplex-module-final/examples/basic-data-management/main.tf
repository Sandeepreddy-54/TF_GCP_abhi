# ===============================================================================
# BASIC DATA MANAGEMENT EXAMPLE
# ===============================================================================
# Simple example demonstrating core data lake and zone setup
# ===============================================================================

terraform {
  required_version = ">= 1.3"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.84"
    }
  }
}

# ===== VARIABLES =====

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "location" {
  description = "GCP region"
  type        = string
  default     = "asia-southeast1"
}

# ===== BASIC DATA MANAGEMENT =====

module "basic_data_management" {
  source = "../../"  # Reference root module

  project_id = var.project_id
  location   = var.location

  # Enable core capabilities
  enable_data_lake           = true
  enable_data_zones          = true
  enable_governance_policies = false
  enable_metadata_catalog    = false
  enable_data_quality        = false

  # Data Lake Configuration
  lake_config = {
    name         = "basic-data-lake"
    display_name = "Basic Data Lake"
    description  = "Simple data lake for getting started"
  }

  # Data Zones Configuration
  zones_config = {
    "bronze-raw" = {
      type         = "RAW"
      display_name = "Bronze Raw Zone"
      description  = "Raw data ingestion zone"
      
      resource_spec = {
        location_type = "MULTI_REGION"
      }
      
      discovery = {
        enabled  = true
        schedule = "0 */6 * * *"  # Every 6 hours
      }
    }
    
    "silver-processed" = {
      type         = "CURATED"
      display_name = "Silver Processed Zone"
      description  = "Cleaned and processed data"
      
      resource_spec = {
        location_type = "MULTI_REGION"
      }
      
      discovery = {
        enabled  = true
        schedule = "0 */8 * * *"  # Every 8 hours
      }
    }
  }
}

# ===== OUTPUTS =====

output "data_lake_info" {
  description = "Basic data lake information"
  value = {
    lake_id   = module.basic_data_management.data_lake_info.id
    lake_name = module.basic_data_management.data_lake_info.name
    location  = module.basic_data_management.data_lake_info.location
    state     = module.basic_data_management.data_lake_info.state
  }
}

output "zones_created" {
  description = "Data zones created"
  value = {
    total_zones = length(module.basic_data_management.zones_summary)
    zones       = keys(module.basic_data_management.zones_summary)
  }
}

output "console_links" {
  description = "Quick access links to GCP console"
  value = {
    dataplex_overview = "https://console.cloud.google.com/dataplex?project=${var.project_id}"
    lake_console      = "https://console.cloud.google.com/dataplex/lakes/basic-data-lake/overview?project=${var.project_id}"
  }
}
