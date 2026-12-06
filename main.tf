locals {
  servers = zipmap(var.server_name, var.linode_image)
}

resource "linode_instance" "linode-server" {
  for_each         = local.servers
  label            = each.key
  image            = each.value
  tags             = var.linode_tags
  region           = var.linode_region
  type             = var.linode_type
  authorized_keys  = [var.authorized_keys]
  watchdog_enabled = true

  lifecycle {
    ignore_changes = [
      authorized_keys,
      image,
    ]
  }
}

resource "cloudflare_dns_record" "cloudflare-dns" {
  for_each = linode_instance.linode-server
  zone_id  = var.cloudflare_zone_id
  name     = each.key
  content  = each.value.ip_address
  type     = "A"
  proxied  = false
  ttl      = 60
  comment  = "Managed by Terraform"
}

resource "time_sleep" "wait_300_seconds" {
  depends_on      = [cloudflare_dns_record.cloudflare-dns]
  create_duration = "300s"
}

resource "linode_rdns" "my_rdns" {
  depends_on = [time_sleep.wait_300_seconds]
  for_each   = linode_instance.linode-server
  address    = each.value.ip_address
  rdns       = cloudflare_dns_record.cloudflare-dns[each.key].name
}
