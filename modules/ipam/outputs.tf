output "reservation" {
    value = local.iscidr ? var.address_space : module.ipam.reservation
}