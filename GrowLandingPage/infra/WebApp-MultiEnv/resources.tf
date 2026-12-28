resource "azurerm_resource_group" "rg" {
  name     = var.rgname
  location = var.location
}

# One plan (the VM you pay for) hosts all the web apps.
resource "azurerm_service_plan" "asp" {
  name                = var.appserviceplanname
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Linux"
  sku_name            = var.sku
}

# for_each repeats this block for every entry in var.environments.
# each.key = dev / qa / prod, each.value = Development / Staging / Production
resource "azurerm_linux_web_app" "app" {
  for_each = var.environments

  name                = "${var.appname_prefix}-${each.key}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  service_plan_id     = azurerm_service_plan.asp.id
  https_only          = true

  site_config {
    application_stack {
      dotnet_version = "10.0"
    }
  }

  app_settings = {
    ASPNETCORE_ENVIRONMENT = each.value
  }

  tags = {
    environment = each.key
  }
}
