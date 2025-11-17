output "function_app_name" {
  value       = azurerm_windows_function_app.main.name
  description = "Nombre de la Function App creada"
}

output "function_url" {
  value       = azurerm_function_app_function.http_trigger.invocation_url
  description = "URL de invocacion de la funcion HTTP"
}

output "resource_group_name" {
  value       = azurerm_resource_group.main.name
  description = "Nombre del grupo de recursos"
}

output "azure_region" {
  value       = azurerm_resource_group.main.location
  description = "Region donde se desplegaron los recursos"
}
