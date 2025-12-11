output "app_service_default_hostname" {
  value = azurerm_linux_web_app.main.default_hostname
}

output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

output "storage_account_name" {
  value = azurerm_storage_account.main.name
}