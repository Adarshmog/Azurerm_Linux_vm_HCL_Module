resource "azurerm_resource_group" "rg" {
name = "OEEAN"
location = "west us"
}

resource "azurerm_virtual_network" "vnet" {
name = "ocean-vnet"
resource_group_name = azurerm_resource_group.rg.name
location = azurerm_resource_group.rg.location
address_space = ["10.34.0.0/16"]
}

resource "azurerm_subnet" "subnet" {
name = "ocean-subnet"
resource_group_name = azurerm_resource_group.rg.name
virtual_network_name = azurerm_virtual_network.vnet.name
address_prefixes = ["10.34.1.0/24"]
}

resource "azurerm_public_ip" "pip" {
name = "ocean-pip"
resource_group_name = azurerm_resource_group.rg.name
location = azurerm_resource_group.rg.location
allocation_method = "Static"
sku = "Standard"
}

resource "azurerm_network_interface" "nic" {
name = "ocean-nic"
resource_group_name = azurerm_resource_group.rg.name
location = azurerm_resource_group.rg.location

ip_configuration {
name = "internal"
subnet_id = azurerm_subnet.subnet.id
private_ip_address_allocation = "Dynamic"
public_ip_address_id = azurerm_public_ip.pip.id
}
}

resource "azurerm_network_security_group" "nsg" {
name = "ocean-nsg"
resource_group_name = azurerm_resource_group.rg.name
location = azurerm_resource_group.rg.location

security_rule {
name = "AllowSsh"
priority = "1001"
direction = "Inbound"
access = "Allow"
protocol = "Tcp"
destination_port_range = "22"
source_port_range = "*"
source_address_prefix = "*"
destination_address_prefix = "*"
}
}

resource "azurerm_network_interface_security_group_association" "group" {
network_interface_id = azurerm_network_interface.nic.id
network_security_group_id = azurerm_network_security_group.nsg.id
}

resource "azurerm_linux_virtual_machine" "vm" {
name = "Ultra-max"
resource_group_name = azurerm_resource_group.rg.name
location = azurerm_resource_group.rg.location
size = var.vm_size
admin_username = "Adarsh"
network_interface_ids = [azurerm_network_interface.nic.id]

admin_ssh_key {
username = "Adarsh"
public_key = file(var.public_key_path)
}

os_disk {
caching = "ReadWrite"
storage_account_type = "Standard_LRS"
disk_size_gb = 40
}

source_image_reference {
publisher = "Canonical"
offer = "0001-com-ubuntu-server-jammy"
sku = "22_04-LTS"
version = "latest"
}
}
