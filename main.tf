module "vm" {
  source          = "./modules/vm"
  vm_size         = var.vm_size
  public_key_path = var.public_key_path
}

