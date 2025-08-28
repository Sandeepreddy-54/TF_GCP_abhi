# Basic Data Management Example

This example demonstrates the **core data lake functionality** of the Dataplex Data Management module with a simple, clean setup.

## 🎯 What This Example Creates

### **📊 Data Lake Foundation**
- **Data Lake**: `basic-data-lake` with centralized management
- **Bronze Zone**: Raw data ingestion with automated discovery
- **Silver Zone**: Processed data storage with quality controls

### **🏗️ Simple Architecture**
```
Data Lake: basic-data-lake
├── Bronze Zone (RAW)
│   ├── Raw data ingestion
│   ├── Discovery every 6 hours
│   └── Multi-region storage
└── Silver Zone (CURATED) 
    ├── Processed data
    ├── Discovery every 8 hours
    └── Multi-region storage
```

## 🚀 Quick Deploy

### **Prerequisites**
```bash
# Enable required APIs
gcloud services enable dataplex.googleapis.com
```

### **Deploy**
```bash
# Set your project
export TF_VAR_project_id="your-gcp-project-id"

# Deploy basic data lake
terraform init
terraform plan
terraform apply
```

## 📋 Configuration

### **Variables**
| Variable | Description | Default |
|----------|-------------|---------|
| `project_id` | GCP project ID | Required |
| `location` | GCP region | `asia-southeast1` |

### **Features Enabled**
- ✅ Data Lake Foundation
- ✅ Data Zones (Bronze + Silver)
- ❌ Metadata Catalog
- ❌ Governance Policies  
- ❌ Data Quality Rules

## 📊 Expected Outputs

After deployment:
```hcl
data_lake_info = {
  lake_id   = "projects/your-project/locations/asia-southeast1/lakes/basic-data-lake"
  lake_name = "basic-data-lake"
  location  = "asia-southeast1"
  state     = "ACTIVE"
}

zones_created = {
  total_zones = 2
  zones       = ["bronze-raw", "silver-processed"]
}
```

## 🔗 Console Access

- **Dataplex Overview**: Auto-generated console link
- **Lake Management**: Direct link to your data lake

## 🎯 Next Steps

1. **Add Data Assets**: Connect BigQuery datasets and GCS buckets
2. **Enable Discovery**: Let Dataplex automatically discover your data
3. **Explore Catalog**: Use the complete-catalog example for metadata management

## 💡 Perfect For

- **Getting Started**: First time with Dataplex
- **Simple Use Cases**: Basic data lake without complex governance
- **Learning**: Understanding core Dataplex concepts

This example provides a solid foundation that you can extend with additional capabilities as your needs grow!
