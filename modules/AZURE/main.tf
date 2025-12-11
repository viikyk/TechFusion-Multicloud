# Resource Group
resource "azurerm_resource_group" "main" {
  name     = "rg-techfusion-lab"
  location = var.location
}

# Virtual Network
resource "azurerm_virtual_network" "main" {
  name                = "vnet-techfusion-lab"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = [var.vnet_cidr]
}

# Subnet
resource "azurerm_subnet" "public" {
  name                 = "subnet-public"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.subnet_cidr
}

# Storage Account
resource "azurerm_storage_account" "main" {
  name                     = "sttf${substr(md5(azurerm_resource_group.main.name), 0, 8)}"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"
}

# App Service Plan FREE
resource "azurerm_service_plan" "main" {
  name                = "asp-techfusion-free"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  os_type             = "Linux"
  sku_name            = "F1"
}

# Linux Web App
resource "azurerm_linux_web_app" "main" {
  name                = "app-techfusion-${substr(md5(azurerm_resource_group.main.name), 0, 4)}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  service_plan_id     = azurerm_service_plan.main.id

  site_config {
    application_stack {
      dotnet_version = "7.0"
    }
    always_on = false
  }

  app_settings = {
    "S3_BUCKET"      = var.s3_bucket_name
    "DYNAMODB_TABLE" = var.dynamodb_table_name
    "AWS_REGION"     = "us-east-1"
  }

  tags = {
    Project     = "TechFusion"
    Environment = "Lab"
  }
}