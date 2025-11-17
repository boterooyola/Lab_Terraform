resource "random_string" "unique_suffix" {
  length  = 6
  special = false
  upper   = false
  numeric = true
}

locals {
  resource_prefix      = lower("${var.app_name}-${var.environment}")
  unique_name          = "${local.resource_prefix}-${random_string.unique_suffix.result}"
  storage_account_name = lower(replace("${var.app_name}${var.environment}${random_string.unique_suffix.result}", "-", ""))
  
  common_tags = merge(
    {
      Environment = var.environment
      ManagedBy   = "Terraform"
      Project     = var.app_name
    },
    var.tags
  )
}

resource "azurerm_resource_group" "main" {
  name     = "${local.unique_name}-rg"
  location = var.azure_region
  tags     = local.common_tags
}

resource "azurerm_storage_account" "function_storage" {
  name                     = substr(local.storage_account_name, 0, 24)
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"
  
  tags = local.common_tags
}

resource "azurerm_service_plan" "consumption" {
  name                = "${local.unique_name}-plan"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  os_type             = "Windows"
  sku_name            = "Y1"
  
  tags = local.common_tags
}

resource "azurerm_windows_function_app" "main" {
  name                       = "${local.unique_name}-app"
  resource_group_name        = azurerm_resource_group.main.name
  location                   = azurerm_resource_group.main.location
  service_plan_id            = azurerm_service_plan.consumption.id
  storage_account_name       = azurerm_storage_account.function_storage.name
  storage_account_access_key = azurerm_storage_account.function_storage.primary_access_key
  
  site_config {
    application_stack {
      node_version = var.function_runtime
    }
    
    cors {
      allowed_origins = ["*"]
    }
  }
  
  app_settings = {
    "FUNCTIONS_WORKER_RUNTIME" = "node"
  }
  
  tags = local.common_tags
}

resource "azurerm_function_app_function" "http_trigger" {
  name            = "HttpProcessor"
  function_app_id = azurerm_windows_function_app.main.id
  language        = "Javascript"
  
  file {
    name    = "index.js"
    content = file("${path.module}/../function/index.js")
  }
  
  test_data = jsonencode({
    name = "Terraform"
  })
  
  config_json = jsonencode({
    bindings = [
      {
        authLevel = "anonymous"
        type      = "httpTrigger"
        direction = "in"
        name      = "req"
        methods   = ["get", "post"]
      },
      {
        type      = "http"
        direction = "out"
        name      = "res"
      }
    ]
  })
}
