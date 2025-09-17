output "public_ip" {
  value = azurerm_public_ip.pip.ip_address
}

output "vm_id" {
  value = module.vm1.vm_id
}
