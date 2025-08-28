# ===============================================================================
# DATAPLEX DATA MANAGEMENT MODULE
# ===============================================================================
# Comprehensive data management with clear capability separation:
# - Data Governance (policies, compliance, ownership)
# - Metadata Catalog (discovery, profiling, cataloging)
# - Data Quality (validation, monitoring, scoring)
# - Data Lineage (tracking, transformations, dependencies)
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

# ===== DATA SOURCES =====
data "google_project" "current" {
  project_id = var.project_id
}

# ===== LOCAL VALUES =====
locals {
  # Base labels applied to all resources
  base_labels = merge(
    {
      managed_by   = "terraform"
      module       = "dataplex-data-management"
      project_id   = var.project_id
      location     = var.location
    },
    var.global_labels
  )

  # Governance labels
  governance_labels = merge(
    local.base_labels,
    {
      capability = "governance"
      purpose    = "data-policies"
    }
  )

  # Catalog labels
  catalog_labels = merge(
    local.base_labels,
    {
      capability = "catalog"
      purpose    = "metadata-management"
    }
  )

  # Quality labels
  quality_labels = merge(
    local.base_labels,
    {
      capability = "quality"
      purpose    = "data-validation"
    }
  )
}

# ===============================================================================
# DATA LAKE FOUNDATION
# ===============================================================================

resource "google_dataplex_lake" "data_lake" {
  count = var.enable_data_lake ? 1 : 0

  project      = var.project_id
  location     = var.location
  name         = var.lake_config.name
  display_name = var.lake_config.display_name
  description  = var.lake_config.description

  labels = merge(local.base_labels, var.lake_config.labels)

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}

# ===============================================================================
# DATA ZONES (Storage Areas)
# ===============================================================================

resource "google_dataplex_zone" "data_zones" {
  for_each = var.enable_data_zones ? var.zones_config : {}

  project      = var.project_id
  location     = var.location
  lake         = var.enable_data_lake ? google_dataplex_lake.data_lake[0].name : var.lake_config.name
  name         = each.key
  type         = each.value.type
  display_name = each.value.display_name
  description  = each.value.description

  labels = merge(local.base_labels, each.value.labels)

  # Discovery configuration
  discovery_spec {
    enabled = each.value.discovery.enabled
    schedule = each.value.discovery.schedule
    include_patterns = each.value.discovery.include_patterns
    exclude_patterns = each.value.discovery.exclude_patterns

    # CSV options
    csv_options {
      header_rows            = each.value.discovery.csv_options.header_rows
      delimiter              = each.value.discovery.csv_options.delimiter
      encoding               = each.value.discovery.csv_options.encoding
      disable_type_inference = each.value.discovery.csv_options.disable_type_inference
    }

    # JSON options
    json_options {
      encoding               = each.value.discovery.json_options.encoding
      disable_type_inference = each.value.discovery.json_options.disable_type_inference
    }
  }

  # Resource specification
  resource_spec {
    location_type = each.value.resource_spec.location_type
  }

  depends_on = [google_dataplex_lake.data_lake]

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}

# ===============================================================================
# DATA GOVERNANCE CAPABILITIES
# ===============================================================================

# Governance Policies (Aspect Types for governance metadata)
resource "google_dataplex_aspect_type" "governance_policies" {
  for_each = var.enable_governance_policies ? var.governance_config.policies : {}

  project         = var.project_id
  location        = var.location
  aspect_type_id  = each.key
  display_name    = each.value.display_name
  description     = each.value.description

  labels = merge(local.governance_labels, each.value.labels)

  metadata_template = jsonencode(each.value.metadata_template)

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}

# ===============================================================================
# METADATA CATALOG CAPABILITIES
# ===============================================================================

# Entry Types for catalog
resource "google_dataplex_entry_type" "catalog_entry_types" {
  for_each = var.enable_metadata_catalog ? var.catalog_config.entry_types : {}

  project        = var.project_id
  location       = var.location
  entry_type_id  = each.key
  display_name   = each.value.display_name
  description    = each.value.description

  labels = merge(local.catalog_labels, each.value.labels)

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}

# Entry Groups for organizing catalog entries
resource "google_dataplex_entry_group" "catalog_entry_groups" {
  for_each = var.enable_metadata_catalog ? var.catalog_config.entry_groups : {}

  project        = var.project_id
  location       = var.location
  entry_group_id = each.key
  display_name   = each.value.display_name
  description    = each.value.description

  labels = merge(local.catalog_labels, each.value.labels)

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}

# Catalog Entries
resource "google_dataplex_entry" "catalog_entries" {
  for_each = var.enable_metadata_catalog ? var.catalog_config.entries : {}

  project      = var.project_id
  location     = var.location
  entry_group_id = lookup(each.value, "entry_group_key", "production-data")
  entry_id     = each.value.entry_id
  entry_type   = replace(
    google_dataplex_entry_type.catalog_entry_types[each.value.entry_type_key].name,
    "projects/${var.project_id}/",
    "projects/${data.google_project.current.number}/"
  )

  depends_on = [
    google_dataplex_entry_group.catalog_entry_groups,
    google_dataplex_entry_type.catalog_entry_types
  ]

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}

# ===============================================================================
# DATA QUALITY CAPABILITIES
# ===============================================================================

# Quality Rules (Aspect Types for quality metadata)
resource "google_dataplex_aspect_type" "quality_rules" {
  for_each = var.enable_data_quality ? var.quality_config.rules : {}

  project         = var.project_id
  location        = var.location
  aspect_type_id  = each.key
  display_name    = each.value.display_name
  description     = each.value.description

  labels = merge(local.quality_labels, each.value.labels)

  metadata_template = jsonencode(each.value.metadata_template)

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}
