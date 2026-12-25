data "cloudflare_zone" "sonagi_space" {
  name = "sonagi.space"
}

locals {
  zone_id    = data.cloudflare_zone.sonagi_space.id
  account_id = data.cloudflare_zone.sonagi_space.account_id
}

# atelier.sonagi.space를 Pages custom domain으로 직접 연결한다.
# atelier는 sonagi-atelier Pages 프로젝트를 가리킨다.
# code.sonagi.space는 2026-12-25 퇴역(410 Gone)해 cloudflare_record.code를 제거했다.
# ide.sonagi.space는 Cloudflare Access + 와일드카드 터널 -> NPM -> 100.69.255.15:8795 경로다.
resource "cloudflare_record" "atelier" {
  zone_id = local.zone_id
  name    = "atelier"
  type    = "CNAME"
  content = "sonagi-atelier.pages.dev"
  proxied = true
  comment = "OPS-20: atelier Pages custom domain"
}


