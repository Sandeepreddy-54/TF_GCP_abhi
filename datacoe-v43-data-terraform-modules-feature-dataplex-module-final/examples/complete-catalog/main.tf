# ===============================================================================
# COMPLETE CATALOG EXAMPLE
# ===============================================================================
# Demonstrates full metadata catalog capabilities including:
# - Entry Types, Entry Groups, and Catalog Entries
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
  default     = "asia-southeast1"  # Singapore region
}

# ===== DATA MANAGEMENT WITH COMPLETE CATALOG =====

module "complete_data_management" {
  source = "../../"  # Reference root module

  project_id = var.project_id
  location   = var.location

  global_labels = {
    environment = "demo"
    team        = "data-engineering"
    purpose     = "catalog-demo"
  }

  # ===== ENABLE ALL CAPABILITIES =====
  enable_data_lake           = true
  enable_data_zones          = true
  enable_governance_policies = true
  enable_metadata_catalog    = true   # ✅ Enable complete catalog
  enable_data_quality        = true

  # ===== DATA LAKE =====
  lake_config = {
    name         = "catalog-demo-lake"
    display_name = "Catalog Demo Lake"
    description  = "Demonstrating complete catalog capabilities"
  }

  # ===== DATA ZONES =====
  zones_config = {
    "bronze-ingestion" = {
      type         = "RAW"
      display_name = "Bronze Ingestion Zone"
      description  = "Raw data ingestion with catalog integration"
      
      resource_spec = {
        location_type = "MULTI_REGION"
      }
      
      discovery = {
        enabled  = true
        schedule = "0 */4 * * *"  # Every 4 hours
      }
    }
    
    "silver-processed" = {
      type         = "CURATED"
      display_name = "Silver Processed Zone"
      description  = "Processed data with metadata enrichment"
      
      resource_spec = {
        location_type = "MULTI_REGION"
      }
      
      discovery = {
        enabled  = true
        schedule = "0 */8 * * *"  # Every 8 hours
      }
    }
  }

  # ===== GOVERNANCE POLICIES =====
  governance_config = {
    policies = {
      "data-classification" = {
        display_name = "Data Classification"
        description  = "Core data classification policy"
        
        metadata_template = {
          name = "classification_template"
          type = "record"
          recordFields = [
            {
              name  = "sensitivity_level"
              type  = "enum"
              index = 1
              annotations = {
                displayName = "Data Sensitivity"
                description = "Classification of data sensitivity"
              }
              constraints = {
                required = true
              }
              enumValues = [
                { index = 1, name = "PUBLIC" },
                { index = 2, name = "INTERNAL" },
                { index = 3, name = "CONFIDENTIAL" },
                { index = 4, name = "RESTRICTED" }
              ]
            }
          ]
        }
      }
    }
  }

  # ===== COMPLETE METADATA CATALOG =====
  catalog_config = {
    # Entry Types - Define what kinds of data assets you catalog
    entry_types = {
      "dataset" = {
        display_name = "Dataset Entry Type"
        description  = "For tabular datasets (BigQuery, CSV, Parquet)"
        labels = {
          asset_type = "dataset"
          format     = "tabular"
        }
      }
      
      "model" = {
        display_name = "ML Model Entry Type"
        description  = "For machine learning models and artifacts"
        labels = {
          asset_type = "model"
          category   = "ml"
        }
      }
      
      "document" = {
        display_name = "Document Entry Type"
        description  = "For document assets (reports, specifications)"
        labels = {
          asset_type = "document"
          format     = "unstructured"
        }
      }
    }

    # Entry Groups - Organize your catalog entries
    entry_groups = {
      "production-data" = {
        display_name = "Production Data Assets"
        description  = "Live production data assets and datasets"
        labels = {
          environment = "production"
          criticality = "high"
        }
      }
      
      "ml-assets" = {
        display_name = "Machine Learning Assets"
        description  = "ML models, features, and training data"
        labels = {
          domain      = "machine-learning"
          criticality = "medium"
        }
      }
      
      "analytics-reports" = {
        display_name = "Analytics Reports"
        description  = "Business intelligence and analytics outputs"
        labels = {
          domain      = "analytics"
          criticality = "low"
        }
      }
    }

    # Catalog Entries - Actual metadata entries for your assets
    entries = {
      "customer-dataset" = {
        entry_id         = "customer-data"
        entry_type_key   = "dataset"  # References entry_types above
        entry_group_key  = "production-data"  # References entry_groups above
        labels = {
          domain     = "customer"
          tier       = "gold"
          pii        = "true"
        }
      }
      
      "sales-forecast-model" = {
        entry_id         = "sales-forecast"
        entry_type_key   = "model"  # References entry_types above
        entry_group_key  = "ml-assets"  # References entry_groups above
        labels = {
          algorithm  = "prophet"
          accuracy   = "85"
          status     = "production"
        }
      }
      
      "monthly-revenue-report" = {
        entry_id         = "monthly-revenue"
        entry_type_key   = "document"  # References entry_types above
        entry_group_key  = "analytics-reports"  # References entry_groups above
        labels = {
          frequency  = "monthly"
          audience   = "executives"
          format     = "pdf"
        }
      }
    }
  }

  # ===== DATA QUALITY =====
  quality_config = {
    rules = {
      "completeness-validation" = {
        display_name = "Data Completeness Validation"
        description  = "Validates data completeness across all assets"
        
        metadata_template = {
          name = "completeness_template"
          type = "record"
          recordFields = [
            {
              name  = "completeness_score"
              type  = "double"
              index = 1
              annotations = {
                displayName = "Completeness Score"
                description = "Percentage of complete records (0-100)"
              }
            }
          ]
        }
      }
    }
  }
}

# ===== OUTPUTS =====

output "catalog_overview" {
  description = "Complete overview of catalog capabilities"
  value = {
    entry_types_created  = length(module.complete_data_management.catalog_entry_types)
    entry_groups_created = length(module.complete_data_management.catalog_entry_groups)
    entries_created      = length(module.complete_data_management.catalog_entries)
    
    # Detailed breakdown
    entry_types  = keys(module.complete_data_management.catalog_entry_types)
    entry_groups = keys(module.complete_data_management.catalog_entry_groups)
    entries      = keys(module.complete_data_management.catalog_entries)
  }
}

output "governance_and_catalog" {
  description = "Combined governance and catalog summary"
  value = {
    governance = {
      policies_created = module.complete_data_management.governance_summary.total_policies
      policy_names     = module.complete_data_management.governance_summary.policy_names
    }
    
    catalog = {
      entry_types_count  = module.complete_data_management.catalog_summary.entry_types_count
      entry_groups_count = module.complete_data_management.catalog_summary.entry_groups_count
      entries_count      = module.complete_data_management.catalog_summary.entries_count
    }
    
    zones = {
      total_zones = module.complete_data_management.zones_summary.total_zones
      zone_types  = module.complete_data_management.zones_summary.zones_by_type
    }
  }
}

output "console_links" {
  description = "Direct links to Google Cloud Console"
  value = {
    dataplex_overview = module.complete_data_management.deployment_summary.console_links.dataplex_overview
    governance        = module.complete_data_management.deployment_summary.console_links.governance
    catalog           = module.complete_data_management.deployment_summary.console_links.catalog
    lake_console      = module.complete_data_management.data_lake.console_url
  }
}

output "deployment_summary" {
  description = "Complete deployment summary"
  value = module.complete_data_management.deployment_summary
}
