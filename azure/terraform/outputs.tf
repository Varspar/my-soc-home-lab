output "resource_group_name" {
  value = azurerm_resource_group.lab.name
}

output "sentinel_workspace_name" {
  value = azurerm_log_analytics_workspace.soc.name
}

output "windows_public_ip" {
  value = azurerm_public_ip.windows.ip_address
}

output "linux_public_ip" {
  value = azurerm_public_ip.linux.ip_address
}

output "linux_private_ip" {
  value = azurerm_network_interface.linux.private_ip_address
}

output "windows_private_ip" {
  value = azurerm_network_interface.windows.private_ip_address
}
