variable "cloudflare_dns_api_token" {
  description = "sonagi.space Zone:DNS:Edit 권한만 가진 Cloudflare API 토큰. CNAME 레코드에만 사용한다."
  type        = string
  sensitive   = true
}
