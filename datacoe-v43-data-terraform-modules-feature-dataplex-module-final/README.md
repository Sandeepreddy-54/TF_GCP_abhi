# Terraform Google Dataplex Data Management Module

A comprehensive Terraform module for managing Google Cloud Dataplex data lakes with metadata catalog, governance policies, and data quality capabilities.

## Features

- **🏞️ Data Lake Management**: Complete data lake foundation with zones
- **📚 Metadata Catalog**: Asset discovery with entry types, groups, and entries  
- **🛡️ Governance Policies**: Data classification and compliance management
- **✅ Data Quality**: Automated validation and monitoring rules
- **� Multi-Region Support**: Optimized for global deployments

## Usage

### Basic Example

```hcl
module "dataplex_data_lake" {
  source = "github.com/pru-datacoe/datacoe-v43-data-terraform-modules"

  project_id = "your-gcp-project-id"
  location   = "asia-southeast1"
  
  # Enable core capabilities
  enable_data_lake    = true
  enable_data_zones   = true
  enable_metadata_catalog = true

  # Data Lake Configuration
  lake_config = {
    name         = "my-data-lake"
    display_name = "My Data Lake"
    description  = "Enterprise data lake"
  }

  # Data Zones
  zones_config = {
    "bronze" = {
      type         = "RAW"
      display_name = "Bronze Zone"
      description  = "Raw data ingestion"
      resource_spec = {
        location_type = "MULTI_REGION"
      }
    }
    "silver" = {
      type         = "CURATED"
      display_name = "Silver Zone"
      description  = "Processed data"
      resource_spec = {
        location_type = "MULTI_REGION"
      }
    }
  }
}
```

## Examples

| Example | Description | Use Case |
|---------|-------------|----------|
| [basic-data-management](./examples/basic-data-management/) | Simple data lake setup | Getting started, basic data lake |
| [complete-catalog](./examples/complete-catalog/) | Full catalog with metadata | Enterprise catalog, governance |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.3 |
| google | >= 4.84 |

### APIs

The following APIs must be enabled in your GCP project:

```bash
gcloud services enable dataplex.googleapis.com
gcloud services enable datacatalog.googleapis.com
```

### Permissions

The service account or user running Terraform needs:

- `roles/dataplex.admin`
- `roles/datacatalog.admin`

## Providers

| Name | Version |
|------|---------|
| google | >= 4.84 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| project_id | GCP project ID | `string` | n/a | yes |
| location | GCP region for resources | `string` | n/a | yes |
| enable_data_lake | Enable data lake creation | `bool` | `true` | no |
| enable_data_zones | Enable data zones creation | `bool` | `true` | no |
| enable_metadata_catalog | Enable metadata catalog | `bool` | `false` | no |
| enable_governance_policies | Enable governance policies | `bool` | `false` | no |
| enable_data_quality | Enable data quality rules | `bool` | `false` | no |

## Outputs

| Name | Description |
|------|-------------|
| data_lake_info | Data lake details and status |
| zones_summary | Created zones information |
| catalog_overview | Metadata catalog summary |
| console_links | Direct GCP console links |
| deployment_summary | Complete deployment summary |

## License

Apache 2.0 Licensed.

## Contributing

Contributions are welcome! Please read our contributing guidelines and submit pull requests to our repository.
  --member="serviceAccount:tf-dataplex-catalog-lab@your-project-id.iam.gserviceaccount.com" \
  --role="roles/bigquery.admin"

gcloud projects add-iam-policy-binding your-project-id \
  --member="serviceAccount:tf-dataplex-catalog-lab@your-project-id.iam.gserviceaccount.com" \
  --role="roles/storage.admin"
```

### Required Tools and Software

| Tool | Version | Purpose |
|------|---------|---------|
| Terraform | >= 1.3 | Infrastructure as Code |
| Google Cloud SDK | Latest | Authentication and API access |
| PowerShell | 5.1+ | Windows command line |
| Git | Latest | Version control |

### Authentication Setup

#### Option 1: Service Account (Recommended for CI/CD)
```bash
# Activate service account
gcloud auth activate-service-account tf-dataplex-catalog-lab@your-project-id.iam.gserviceaccount.com \
  --key-file=path/to/service-account-key.json

# Set project
gcloud config set project your-project-id
```

#### Option 2: User Account (Development)
```bash
# Login with user account
gcloud auth login

# Set application default credentials
gcloud auth application-default login

# Set project
gcloud config set project your-project-id
```

## 📁 Project Structure

```
📁 dataplex-terraform/
├── 📄 main.tf                    # Root module configuration
├── 📄 variables.tf               # Variable definitions
├── 📄 outputs.tf                 # Output definitions
├── 📄 terraform.tfvars           # Configuration values (keep this file)
├── 📄 terraform.tfvars.example   # Example configuration
├── 📄 README.md                  # This documentation
├── 📄 .gitignore                 # Git ignore rules
├── 📁 modules/
│   └── 📁 dataplex-governance/   # Reusable governance module
│       ├── 📄 main.tf            # Module resources
│       ├── 📄 variables.tf       # Module variables
│       ├── 📄 outputs.tf         # Module outputs
│       ├── 📄 versions.tf        # Provider versions
│       └── 📄 README.md          # Module documentation
├── 📁 examples/
│   ├── 📁 basic/                 # Basic usage example
│   │   ├── 📄 main.tf
│   │   ├── 📄 variables.tf
│   │   └── 📄 outputs.tf
│       ├── 📄 main.tf
│       ├── 📄 variables.tf
│       ├── 📄 outputs.tf
│       └── 📄 terraform.tfvars.example
└── 📁 .terraform/                # Terraform working directory (auto-generated)
```

## ⚙️ Configuration

### terraform.tfvars Configuration
**Important**: Keep the `terraform.tfvars` file for your configuration:

```hcl
# Required configuration
project_id = "your-project-id"
region     = "asia-southeast1" 
location   = "asia-southeast1"

# Optional labels
labels = {
  environment = "poc"
  team        = "data-governance"
  purpose     = "dataplex-universal-catalog"
}
```

### Environment Variables (Optional)
```bash
# Set Google Cloud credentials (if not using gcloud auth)
$env:GOOGLE_APPLICATION_CREDENTIALS = "path/to/service-account-key.json"

# Set Terraform log level for debugging
$env:TF_LOG = "INFO"
```


## 🔗 Using Existing Resources

### Integrating with Existing GCS Buckets

The Dataplex module can work with your existing Google Cloud Storage buckets as data assets:

```hcl
# Example: Add existing GCS bucket as a data asset
resource "google_dataplex_asset" "gcs_asset" {
  name         = "existing-gcs-data"
  location     = var.location
  lake         = module.dataplex_governance.lake_name
  dataplex_zone = "raw-zone"  # Create zones separately
  
  resource_spec {
    name = "projects/${var.project_id}/buckets/your-existing-bucket"
    type = "STORAGE_BUCKET"
  }

  discovery_spec {
    enabled = true
    schedule = "0 * * * *"  # Hourly discovery
  }
}
```

**Existing GCS Bucket Configuration**:
```bash
# List existing buckets
gsutil ls

# Check bucket location (must match Dataplex region)
gsutil ls -L -b gs://your-existing-bucket

# Grant Dataplex service account access
gsutil iam ch serviceAccount:service-PROJECT_NUMBER@gcp-sa-dataplex.iam.gserviceaccount.com:objectViewer gs://your-existing-bucket
```

### Integrating with Existing BigQuery Datasets

Connect your existing BigQuery datasets to Dataplex for governance:

```hcl
# Example: Add existing BigQuery dataset as a data asset
resource "google_dataplex_asset" "bq_asset" {
  name         = "existing-bq-data"
  location     = var.location
  lake         = module.dataplex_governance.lake_name
  dataplex_zone = "curated-zone"  # Create zones separately
  
  resource_spec {
    name = "projects/${var.project_id}/datasets/your_existing_dataset"
    type = "BIGQUERY_DATASET"
  }

  discovery_spec {
    enabled = true
    schedule = "0 2 * * *"  # Daily discovery at 2 AM
  }
}
```

**Existing BigQuery Dataset Setup**:
```bash
# List existing datasets
bq ls --project_id=your-project-id

# Check dataset location
bq show --format=prettyjson your-project-id:your_existing_dataset

# Grant Dataplex access to BigQuery dataset
bq show --format=prettyjson your-project-id:your_existing_dataset
# Add dataplex service account as BigQuery Data Viewer
```

### Creating Dataplex Zones for Existing Resources

Before adding assets, create appropriate zones:

```hcl
# Raw zone for landing/raw data (GCS buckets)
resource "google_dataplex_zone" "raw_zone" {
  discovery_spec {
    enabled = true
    schedule = "0 * * * *"
  }

  lake     = module.dataplex_governance.lake_name
  location = var.location
  name     = "raw-zone"

  resource_spec {
    location_type = "SINGLE_REGION"
  }

  type = "RAW"
}

# Curated zone for processed data (BigQuery datasets)
resource "google_dataplex_zone" "curated_zone" {
  discovery_spec {
    enabled = true
    schedule = "0 2 * * *"
  }

  lake     = module.dataplex_governance.lake_name
  location = var.location
  name     = "curated-zone"

  resource_spec {
    location_type = "SINGLE_REGION"
  }

  type = "CURATED"
}
```

### Applying Aspect Types to Existing Resources

Use the created aspect types with your existing data:

```hcl
# Apply finance governance to existing BigQuery table
resource "google_dataplex_entry" "finance_table_entry" {
  entry_id = "finance-sales-data"
  location = var.location
  
  fully_qualified_name = "bigquery:your-project-id.finance_dataset.sales_table"
  entry_type = "projects/${var.project_id}/locations/${var.location}/entryTypes/finance-governance"
  
  aspects = {
    finance-governance = jsonencode({
      data_owner_email = "finance.team@company.com"
      sensitivity_level = "Confidential"
      retention_period = "7"
      cost_center = "FIN-001"
    })
  }
}

# Apply data quality monitoring to existing dataset
resource "google_dataplex_entry" "quality_monitoring_entry" {
  entry_id = "quality-customer-data"
  location = var.location
  
  fully_qualified_name = "bigquery:your-project-id.customer_dataset.customer_profiles"
  entry_type = "projects/${var.project_id}/locations/${var.location}/entryTypes/data-quality"
  
  aspects = {
    data-quality = jsonencode({
      quality_score_threshold = "85"
      monitoring_frequency = "Daily"
    })
  }
}
```

### Working with Existing Dataflow/Dataproc Jobs

Connect existing data processing jobs to Dataplex:

```bash
# List existing Dataflow jobs
gcloud dataflow jobs list --region=asia-southeast1

# List existing Dataproc clusters
gcloud dataproc clusters list --region=asia-southeast1

# Grant Dataplex permissions to existing Dataproc service account
gcloud projects add-iam-policy-binding your-project-id \
  --member="serviceAccount:your-dataproc-sa@your-project-id.iam.gserviceaccount.com" \
  --role="roles/dataplex.viewer"
```

### Integration with Existing Cloud Composer/Airflow

Connect your existing workflow orchestration:

```python
# Example Airflow DAG to trigger Dataplex discovery
from airflow import DAG
from airflow.providers.google.cloud.operators.dataplex import DataplexCreateTaskOperator

# Trigger Dataplex discovery after data pipeline completion
dataplex_discovery = DataplexCreateTaskOperator(
    task_id='trigger_dataplex_discovery',
    project_id='your-project-id',
    region='asia-southeast1',
    lake_id='data-governance-lake',
    body={
        'type': 'SPARK',
        'execution_spec': {
            'service_account': 'dataplex-sa@your-project-id.iam.gserviceaccount.com'
        }
    },
    dag=dag
)
```

### Best Practices for Existing Resources

1. **Incremental Integration**: Start with one dataset/bucket, then expand
2. **Permission Alignment**: Ensure consistent IAM permissions across resources
3. **Naming Convention**: Use consistent naming for easy discovery
4. **Region Consistency**: Keep all resources in the same region as Dataplex
5. **Monitoring Setup**: Configure alerts for discovery failures

### Common Integration Patterns

```hcl
# Pattern 1: Data Lake Architecture
# Raw Zone: GCS buckets for landing data
# Curated Zone: BigQuery datasets for processed data
# Governance: Aspect types applied across both layers

# Pattern 2: Multi-Domain Setup
# Finance Domain: Specific buckets + datasets with finance governance
# HR Domain: Separate resources with HR governance
# Shared Domain: Common reference data with general governance

# Pattern 3: Environment Separation
# Dev/Test: Lower governance requirements
# Production: Full governance with all aspect types
```

## 🚀 Quick Start

### 1. Prerequisites Check
```bash
# Verify gcloud authentication
gcloud auth list

# Verify project access
gcloud projects describe your-project-id

# Check enabled APIs
gcloud services list --enabled
```

### 2. Initialize and Deploy
```bash
# Clone or navigate to project
cd dataplex-terraform

# Initialize Terraform
terraform init

# Review execution plan
terraform plan

# Deploy infrastructure
terraform apply

# Verify deployment
terraform show
```

### 3. Verify Deployment
```bash
# Check Dataplex lake
gcloud dataplex lakes list --location=asia-southeast1

# Check aspect types
gcloud dataplex aspect-types list --location=asia-southeast1

# View in Google Cloud Console
# Navigate to: Cloud Console > Dataplex > Manage > Lakes
```

## 🎯 Features

### Dataplex Lake Management
- ✅ **Lake Creation/Import**: Manages existing or creates new Dataplex lake
- ✅ **Location Support**: Configurable region (default: asia-southeast1)
- ✅ **Labeling**: Comprehensive resource labeling for governance
- ✅ **Service Account**: Auto-generated service account for lake operations

### Aspect Types for Data Governance
- ✅ **Finance Governance**: Financial data ownership and sensitivity
- ✅ **Data Quality**: Quality metrics and monitoring configuration
- ✅ **Multi-Domain Support**: Extensible to HR, Marketing, Operations
- ✅ **Enum Fields**: Predefined values for consistency
- ✅ **Flexible Schema**: String, enum, and boolean field types

### Module Architecture
- ✅ **Reusable Design**: Module can be used across multiple projects
- ✅ **Input Validation**: Built-in validation for variables
- ✅ **Output Values**: Comprehensive outputs for integration
- ✅ **Version Constraints**: Terraform and provider version management


## 📊 Resources Created

### 1. Dataplex Lake
```
Name: data-governance-lake
Purpose: Primary data lake for governance and discovery
Location: asia-southeast1
Service Account: Auto-generated (service-{project-number}@gcp-sa-dataplex.iam.gserviceaccount.com)
```

### 2. Finance Governance Aspect Type
```
ID: finance-governance
Purpose: Financial data metadata template
Fields:
  - data_owner_email (string, required): Data owner contact
  - sensitivity_level (enum, required): Public|Internal|Confidential|Strictly_Confidential
  - retention_period (string, optional): Data retention in years
  - cost_center (string, optional): Financial cost center code
```

### 3. Data Quality Aspect Type
```
ID: data-quality
Purpose: Data quality metrics and monitoring
Fields:
  - quality_score_threshold (string, required): Minimum quality score (0-100)
  - monitoring_frequency (enum, required): Daily|Weekly|Monthly|On-Demand
```

## 🔧 Advanced Usage

### Using as External Module
```hcl
module "dataplex_governance" {
  source = "git::https://github.com/pru-datacoe/datacoe-v43-data-terraform-modules.git//modules/dataplex-governance?ref=feature/dataplex-module-final"

  project_id = "your-project-id"
  location   = "us-central1"
  lake_name  = "your-custom-lake"
  
  aspect_types = {
    custom-governance = {
      display_name = "Custom Data Governance"
      description  = "Custom domain metadata"
      labels = {
        domain = "custom"
        type   = "governance"
      }
      fields = [
        {
          name         = "department"
          type         = "string"
          display_name = "Department"
          description  = "Owning department"
          index        = 1
          required     = true
        }
      ]
    }
  }
}
```

### Adding New Aspect Types
```hcl
# In your terraform.tfvars or main.tf
aspect_types = {
  hr-governance = {
    display_name = "HR Data Governance"
    description  = "Human resources data governance"
    labels = {
      domain = "hr"
      type   = "governance"
    }
    fields = [
      {
        name         = "employee_data_type"
        type         = "enum"
        display_name = "Employee Data Type"
        description  = "Type of employee information"
        index        = 1
        required     = true
        enum_values  = ["Personal", "Performance", "Compensation", "Benefits"]
      }
    ]
  }
}
```

## 🛠️ Troubleshooting

### Common Issues

#### Authentication Errors
```bash
# Problem: "Error: google: could not find default credentials"
# Solution: Configure authentication
gcloud auth application-default login
# OR
gcloud auth activate-service-account --key-file=path/to/key.json
```

#### API Not Enabled
```bash
# Problem: "Error: googleapi: Error 403: Dataplex API has not been used"
# Solution: Enable required APIs
gcloud services enable dataplex.googleapis.com
```

#### Permission Denied
```bash
# Problem: "Error: googleapi: Error 403: Permission denied"
# Solution: Grant required IAM roles
gcloud projects add-iam-policy-binding PROJECT_ID \
  --member="serviceAccount:SA_EMAIL" \
  --role="roles/dataplex.admin"
```

#### Resource Already Exists
```bash
# Problem: "Error: googleapi: Error 409: Lake already exists"
# Solution: Import existing resource
terraform import module.dataplex_governance.google_dataplex_lake.lake projects/PROJECT_ID/locations/LOCATION/lakes/LAKE_NAME
```

### Debugging Commands
```bash
# Enable Terraform debugging
$env:TF_LOG = "DEBUG"

# Validate configuration
terraform validate

# Check state
terraform state list

# Show specific resource
terraform state show module.dataplex_governance.google_dataplex_lake.lake
```

## 🛠️ Usage Options

### Option 1: Direct Configuration (Current)

```bash
# Use current main.tf (direct resources)
terraform init
terraform plan
terraform apply
```

### Option 2: Module-Based Configuration (Recommended)

```bash
# Switch to module-based approach
mv main.tf main-direct.tf
mv main-module.tf main.tf
mv outputs.tf outputs-direct.tf
mv outputs-module.tf outputs.tf

terraform init
terraform plan
terraform apply
```

### Option 3: Use as External Module

```hcl
module "dataplex_governance" {
  source = "git::https://github.com/your-org/dataplex-terraform.git//modules/dataplex-governance?ref=v1.0.0"

  project_id = "your-project-id"
  location   = "us-central1"
  lake_name  = "your-lake-name"
  
  aspect_types = {
    your-governance = {
      display_name = "Your Data Governance"
      description  = "Your custom metadata template"
      fields = [
        # Your field definitions
      ]
    }
  }
}
```

## 📝 Configuration

### Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `project_id` | GCP project ID | string | - |
| `region` | Region for resources | string | "asia-southeast1" |
| `location` | Location for resources | string | "asia-southeast1" |
| `labels` | Resource labels | map(string) | See variables.tf |

### Module Variables

See [`modules/dataplex-governance/README.md`](modules/dataplex-governance/README.md) for complete module documentation.

## 📤 Outputs

| Name | Description |
|------|-------------|
| `lake_id` | Dataplex Lake ID |
| `lake_name` | Dataplex Lake name |
| `lake_service_account` | Lake service account |
| `aspect_type_ids` | Map of aspect type IDs |
| `aspect_type_names` | Map of aspect type names |
| `aspect_type_uids` | Map of aspect type UIDs |

## 🔧 Prerequisites

- Google Cloud Project with Dataplex API enabled
- Terraform >= 1.3
- Google Cloud Provider >= 5.20
- Appropriate IAM permissions for Dataplex resources

## 📚 Examples

### Basic Usage
See [`examples/basic/`](examples/basic/) for a complete basic example.

### Multi-Domain Usage
```hcl
aspect_types = {
  finance-governance = {
    display_name = "Finance Data Governance"
    description  = "Finance domain metadata"
    fields = [
      {
        name         = "cost_center"
        type         = "string"
        display_name = "Cost Center"
        description  = "Financial cost center"
        index        = 1
        required     = true
      }
    ]
  }
  
  hr-governance = {
    display_name = "HR Data Governance"
    description  = "HR domain metadata"
    fields = [
      {
        name         = "employee_data_type"
        type         = "enum"
        display_name = "Employee Data Type"
        description  = "Type of employee data"
        index        = 1
        required     = true
        enum_values  = ["Personal", "Performance", "Compensation"]
      }
    ]
  }
}
```

## 📈 Outputs

After successful deployment, the following outputs are available:

| Output | Description | Example Value |
|--------|-------------|---------------|
| `lake_id` | Full resource ID of the Dataplex lake | `projects/PROJECT_ID/locations/LOCATION/lakes/LAKE_NAME` |
| `lake_name` | Name of the Dataplex lake | `data-governance-lake` |
| `lake_service_account` | Service account for lake operations | `service-123456789@gcp-sa-dataplex.iam.gserviceaccount.com` |
| `lake_uid` | Unique identifier for the lake | `064d7552-0f5b-49be-aaf6-d31bacb46810` |
| `aspect_type_ids` | Map of aspect type IDs | `{"finance-governance": "projects/.../aspectTypes/finance-governance"}` |
| `aspect_type_names` | Map of aspect type names | `{"finance-governance": "Finance Data Governance"}` |
| `aspect_type_uids` | Map of aspect type UIDs | `{"finance-governance": "1507ce71-c721-40e7-8367-f54321a4bc36"}` |

## 🔄 Deployment Lifecycle

### Development Workflow
```bash
# 1. Make changes to configuration
# 2. Validate changes
terraform validate

# 3. Review plan
terraform plan

# 4. Apply changes
terraform apply

# 5. Verify deployment
terraform output
```

### Production Deployment
```bash
# 1. Use service account authentication
gcloud auth activate-service-account --key-file=sa-key.json

# 2. Initialize with backend configuration
terraform init -backend-config="bucket=your-tf-state-bucket"

# 3. Plan with var file
terraform plan -var-file="prod.tfvars"

# 4. Apply with approval
terraform apply -var-file="prod.tfvars" -auto-approve
```

### Cleanup
```bash
# Destroy all resources (use with caution)
terraform destroy

# Remove specific resources
terraform destroy -target=module.dataplex_governance.google_dataplex_aspect_type.governance_aspects["data-quality"]
```

## 📚 Additional Resources

### Google Cloud Documentation
- [Dataplex Overview](https://cloud.google.com/dataplex/docs)
- [Dataplex API Reference](https://cloud.google.com/dataplex/docs/reference/rest)
- [Terraform Google Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)

### Example Use Cases
- **Data Discovery**: Use aspect types to classify and discover data assets
- **Compliance**: Implement data governance policies across domains
- **Data Quality**: Monitor and enforce data quality standards
- **Multi-Domain Governance**: Extend to HR, Marketing, Operations domains

## 🆘 Support

For issues and questions:
1. Check the [Troubleshooting](#-troubleshooting) section
2. Review [Google Cloud Dataplex documentation](https://cloud.google.com/dataplex/docs)
3. Create an issue in the repository
4. Contact the Data Platform team

---

**Note**: Remember to keep your `terraform.tfvars` file updated with your specific project configuration. This file contains your environment-specific settings and should not be removed.

## 🤝 Contributing

1. **Fork the repository**
2. **Create a feature branch**: `git checkout -b feature/new-aspect-type`
3. **Make changes and test**: Test in `examples/` directory first
4. **Update documentation**: Update README and module documentation
5. **Validate**: Run `terraform validate` and `terraform plan`
6. **Submit PR**: Create a pull request with clear description

### Development Guidelines
- Test all changes in `examples/basic/` before modifying main module
- Update module documentation for any new variables or outputs
- Follow Terraform best practices and naming conventions
- Include examples for new aspect types or features

## 📄 License

This project is for internal use and demonstration purposes within Prudential organization.
