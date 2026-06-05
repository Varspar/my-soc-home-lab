locals {
  name_prefix = lower(replace(var.project_name, "_", "-"))
}

resource "azurerm_resource_group" "lab" {
  name     = "rg-${local.name_prefix}-lab"
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  name                = "vnet-${local.name_prefix}"
  address_space       = ["10.56.0.0/16"]
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags
}

resource "azurerm_subnet" "endpoints" {
  name                 = "snet-endpoints"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = ["10.56.10.0/24"]
}

resource "azurerm_network_security_group" "endpoints" {
  name                = "nsg-${local.name_prefix}-endpoints"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags

  security_rule {
    name                       = "Allow-RDP-From-Home"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = var.source_public_ip_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-SSH-From-Home"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.source_public_ip_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-HTTP-From-Home"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = var.source_public_ip_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-VNet-Lab-Traffic"
    priority                   = 130
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }
}

resource "azurerm_subnet_network_security_group_association" "endpoints" {
  subnet_id                 = azurerm_subnet.endpoints.id
  network_security_group_id = azurerm_network_security_group.endpoints.id
}

resource "azurerm_log_analytics_workspace" "soc" {
  name                = "law-${local.name_prefix}"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

resource "azurerm_sentinel_log_analytics_workspace_onboarding" "soc" {
  workspace_id = azurerm_log_analytics_workspace.soc.id
}

resource "azurerm_public_ip" "windows" {
  name                = "pip-${local.name_prefix}-win"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_public_ip" "linux" {
  name                = "pip-${local.name_prefix}-ubuntu"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_network_interface" "windows" {
  name                = "nic-${local.name_prefix}-win"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags

  ip_configuration {
    name                          = "primary"
    subnet_id                     = azurerm_subnet.endpoints.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.56.10.10"
    public_ip_address_id          = azurerm_public_ip.windows.id
  }
}

resource "azurerm_network_interface" "linux" {
  name                = "nic-${local.name_prefix}-ubuntu"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags

  ip_configuration {
    name                          = "primary"
    subnet_id                     = azurerm_subnet.endpoints.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.56.10.20"
    public_ip_address_id          = azurerm_public_ip.linux.id
  }
}

resource "azurerm_windows_virtual_machine" "windows" {
  name                = "win-endpoint"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  size                = var.windows_vm_size
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  network_interface_ids = [
    azurerm_network_interface.windows.id
  ]
  tags = merge(var.tags, {
    role = "windows-endpoint"
  })

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-azure-edition"
    version   = "latest"
  }
}

resource "azurerm_linux_virtual_machine" "linux" {
  name                            = "ubuntu-web"
  location                        = azurerm_resource_group.lab.location
  resource_group_name             = azurerm_resource_group.lab.name
  size                            = var.linux_vm_size
  admin_username                  = var.admin_username
  admin_password                  = var.admin_password
  disable_password_authentication = false
  network_interface_ids = [
    azurerm_network_interface.linux.id
  ]
  custom_data = base64encode(<<-CLOUDINIT
    #cloud-config
    package_update: true
    packages:
      - apache2
      - auditd
      - openssh-server
    runcmd:
      - systemctl enable apache2 ssh auditd
      - systemctl start apache2 ssh auditd
      - echo "Clifton Vaz Azure SOC Lab - Ubuntu telemetry source" > /var/www/html/index.html
  CLOUDINIT
  )
  tags = merge(var.tags, {
    role = "linux-server"
  })

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}

resource "azurerm_virtual_machine_extension" "windows_ama" {
  name                       = "AzureMonitorWindowsAgent"
  virtual_machine_id         = azurerm_windows_virtual_machine.windows.id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorWindowsAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
  tags                       = var.tags
}

resource "azurerm_virtual_machine_extension" "linux_ama" {
  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = azurerm_linux_virtual_machine.linux.id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
  tags                       = var.tags
}

resource "azurerm_monitor_data_collection_rule" "windows" {
  name                = "dcr-${local.name_prefix}-windows"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags

  destinations {
    log_analytics {
      name                  = "sentinel-workspace"
      workspace_resource_id = azurerm_log_analytics_workspace.soc.id
    }
  }

  data_flow {
    streams      = ["Microsoft-SecurityEvent"]
    destinations = ["sentinel-workspace"]
  }

  data_sources {
    windows_event_log {
      name           = "windows-security-system"
      streams        = ["Microsoft-SecurityEvent"]
      x_path_queries = ["Security!*"]
    }
  }
}

resource "azurerm_monitor_data_collection_rule" "linux" {
  name                = "dcr-${local.name_prefix}-linux"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags

  destinations {
    log_analytics {
      name                  = "sentinel-workspace"
      workspace_resource_id = azurerm_log_analytics_workspace.soc.id
    }
  }

  data_flow {
    streams      = ["Microsoft-Syslog"]
    destinations = ["sentinel-workspace"]
  }

  data_sources {
    syslog {
      name           = "linux-auth-syslog"
      streams        = ["Microsoft-Syslog"]
      facility_names = ["auth", "authpriv", "daemon", "syslog"]
      log_levels     = ["Debug", "Info", "Notice", "Warning", "Error", "Critical", "Alert", "Emergency"]
    }
  }
}

resource "azurerm_monitor_data_collection_rule_association" "windows" {
  name                    = "dcr-assoc-${local.name_prefix}-windows"
  target_resource_id      = azurerm_windows_virtual_machine.windows.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.windows.id
  depends_on              = [azurerm_virtual_machine_extension.windows_ama]
}

resource "azurerm_monitor_data_collection_rule_association" "linux" {
  name                    = "dcr-assoc-${local.name_prefix}-linux"
  target_resource_id      = azurerm_linux_virtual_machine.linux.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.linux.id
  depends_on              = [azurerm_virtual_machine_extension.linux_ama]
}
