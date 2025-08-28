# ===============================================================================
# DATAPLEX DATA MANAGEMENT MODULE - OUTPUTS
# ===============================================================================
# Clear capability-based outputs for comprehensive data management
# ===============================================================================

# ===== DATA LAKE OUTPUTS =====

output "data_lake" {
  description = "Dataplex Lake information and metadata"
  value = var.enable_data_lake ? {
    id            = google_dataplex_lake.data_lake[0].id
    name          = google_dataplex_lake.data_lake[0].name
    display_name  = google_dataplex_lake.data_lake[0].display_name
    description   = google_dataplex_lake.data_lake[0].description
    location      = google_dataplex_lake.data_lake[0].location
    state         = google_dataplex_lake.data_lake[0].state
    create_time   = google_dataplex_lake.data_lake[0].create_time
    update_time   = google_dataplex_lake.data_lake[0].update_time
    labels        = google_dataplex_lake.data_lake[0].labels
    console_url   = "https://console.cloud.google.com/dataplex/lakes/${google_dataplex_lake.data_lake[0].name}/overview?project=${var.project_id}"
  } : null
}

# ===== DATA ZONES OUTPUTS =====

output "data_zones" {
  description = "Created Dataplex Zones for data organization"
  value = {
    for k, v in google_dataplex_zone.data_zones : k => {
      id           = v.id
      name         = v.name
      display_name = v.display_name
      description  = v.description
      type         = v.type
      location     = v.location
      state        = v.state
      create_time  = v.create_time
      update_time  = v.update_time
      labels       = v.labels
      console_url  = "https://console.cloud.google.com/dataplex/zones/${v.name}/overview?project=${var.project_id}"
    }
  }
}

output "zones_summary" {
  description = "Summary of created data zones by type"
  value = {
    total_zones = length(google_dataplex_zone.data_zones)
    zones_by_type = {
      for type in distinct([for zone in google_dataplex_zone.data_zones : zone.type]) :
      type => [for k, zone in google_dataplex_zone.data_zones : k if zone.type == type]
    }
    raw_zones = [
      for k, zone in google_dataplex_zone.data_zones : k if zone.type == "RAW"
    ]
    curated_zones = [
      for k, zone in google_dataplex_zone.data_zones : k if zone.type == "CURATED"
    ]
  }
}

# ===== GOVERNANCE OUTPUTS =====

output "governance_policies" {
  description = "Created governance policies (aspect types)"
  value = {
    for k, v in google_dataplex_aspect_type.governance_policies : k => {
      id                = v.id
      name              = v.name
      display_name      = v.display_name
      description       = v.description
      location          = v.location
      create_time       = v.create_time
      update_time       = v.update_time
      labels            = v.labels
      metadata_template = v.metadata_template
      console_url       = "https://console.cloud.google.com/dataplex/governance/aspect-types/${v.name}?project=${var.project_id}"
    }
  }
}

output "governance_summary" {
  description = "Summary of governance capabilities"
  value = {
    total_policies = length(google_dataplex_aspect_type.governance_policies)
    policy_names   = keys(google_dataplex_aspect_type.governance_policies)
    enabled_capabilities = {
      governance_policies = var.enable_governance_policies
      metadata_catalog    = var.enable_metadata_catalog
      data_quality        = var.enable_data_quality
    }
  }
}

# ===== METADATA CATALOG OUTPUTS =====

output "catalog_entry_types" {
  description = "Created catalog entry types for metadata management"
  value = {
    for k, v in google_dataplex_entry_type.catalog_entry_types : k => {
      id           = v.id
      name         = v.name
      display_name = v.display_name
      description  = v.description
      location     = v.location
      create_time  = v.create_time
      update_time  = v.update_time
      labels       = v.labels
    }
  }
}

output "catalog_entry_groups" {
  description = "Created catalog entry groups for organizing metadata"
  value = {
    for k, v in google_dataplex_entry_group.catalog_entry_groups : k => {
      id           = v.id
      name         = v.name
      display_name = v.display_name
      description  = v.description
      location     = v.location
      create_time  = v.create_time
      update_time  = v.update_time
      labels       = v.labels
    }
  }
}

output "catalog_entries" {
  description = "Created catalog entries for metadata management"
  value = {
    for k, v in google_dataplex_entry.catalog_entries : k => {
      id          = v.id
      name        = v.name
      entry_type  = v.entry_type
      location    = v.location
      create_time = v.create_time
      update_time = v.update_time
    }
  }
}

output "catalog_summary" {
  description = "Summary of metadata catalog capabilities"
  value = {
    entry_types_count  = length(google_dataplex_entry_type.catalog_entry_types)
    entry_groups_count = length(google_dataplex_entry_group.catalog_entry_groups)
    entries_count      = length(google_dataplex_entry.catalog_entries)
    entry_type_names   = keys(google_dataplex_entry_type.catalog_entry_types)
    entry_group_names  = keys(google_dataplex_entry_group.catalog_entry_groups)
    entry_names        = keys(google_dataplex_entry.catalog_entries)
  }
}

# ===== DATA QUALITY OUTPUTS =====

output "quality_rules" {
  description = "Created data quality rules (aspect types)"
  value = {
    for k, v in google_dataplex_aspect_type.quality_rules : k => {
      id                = v.id
      name              = v.name
      display_name      = v.display_name
      description       = v.description
      location          = v.location
      create_time       = v.create_time
      update_time       = v.update_time
      labels            = v.labels
      metadata_template = v.metadata_template
    }
  }
}

output "quality_summary" {
  description = "Summary of data quality capabilities"
  value = {
    total_rules = length(google_dataplex_aspect_type.quality_rules)
    rule_names  = keys(google_dataplex_aspect_type.quality_rules)
  }
}

# ===== COMPREHENSIVE SUMMARY =====

output "deployment_summary" {
  description = "Complete summary of deployed data management capabilities"
  value = {
    lake_deployed = var.enable_data_lake
    lake_info = var.enable_data_lake ? {
      id       = google_dataplex_lake.data_lake[0].id
      name     = google_dataplex_lake.data_lake[0].name
      location = google_dataplex_lake.data_lake[0].location
      state    = google_dataplex_lake.data_lake[0].state
    } : null

    capabilities_enabled = {
      data_zones          = var.enable_data_zones
      governance_policies = var.enable_governance_policies
      metadata_catalog    = var.enable_metadata_catalog
      data_quality        = var.enable_data_quality
    }

    resource_counts = {
      data_zones           = length(google_dataplex_zone.data_zones)
      governance_policies  = length(google_dataplex_aspect_type.governance_policies)
      catalog_entry_types  = length(google_dataplex_entry_type.catalog_entry_types)
      catalog_entry_groups = length(google_dataplex_entry_group.catalog_entry_groups)
      catalog_entries      = length(google_dataplex_entry.catalog_entries)
      quality_rules        = length(google_dataplex_aspect_type.quality_rules)
    }

    console_links = {
      dataplex_overview = "https://console.cloud.google.com/dataplex?project=${var.project_id}"
      governance        = "https://console.cloud.google.com/dataplex/governance?project=${var.project_id}"
      catalog           = "https://console.cloud.google.com/dataplex/catalog?project=${var.project_id}"
    }
  }
}
