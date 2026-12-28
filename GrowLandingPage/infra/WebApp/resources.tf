resource "azurerm_resource_group" "credrg" {
  name     = var.rgname
  location = var.location
}

resource "azurerm_service_plan" "credasp" {
  name                = var.appserviceplanname
  location            = azurerm_resource_group.credrg.location
  resource_group_name = azurerm_resource_group.credrg.name
  os_type             = "Linux"
  sku_name            = "S2"
}

resource "azurerm_linux_web_app" "credwebapp" {
  name                = var.appname
  location            = azurerm_resource_group.credrg.location
  resource_group_name = azurerm_resource_group.credrg.name
  service_plan_id     = azurerm_service_plan.credasp.id

  site_config {
    application_stack {
      dotnet_version = "10.0"
    }
  }

  app_settings = {
    "WEBSITES_ENABLE_APP_SERVICE_STORAGE" = false
  }
}