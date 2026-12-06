output "linode_ip_addr" {
  description = "IP addresses of the created Linode instances, keyed by server name"
  value       = { for name, server in linode_instance.linode-server : name => server.ip_address }
}

output "cloudflare_hostname" {
  description = "Hostnames managed by Cloudflare DNS, keyed by server name"
  value       = { for name, record in cloudflare_dns_record.cloudflare-dns : name => record.name }
}
