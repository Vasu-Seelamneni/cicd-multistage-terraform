output "urls" {
  description = "URL of each web app"
  value       = { for env, app in azurerm_linux_web_app.app : env => "https://${app.default_hostname}" }
}
