output "public_ip_address" {
description = "public ip of the virtual machine"
value = azurerm_public_ip.pip.ip_address
}
