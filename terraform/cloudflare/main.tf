data "cloudflare_zone" "sonagi_space" {
  name = "sonagi.space"
}

locals {
  zone_id    = data.cloudflare_zone.sonagi_space.id
  account_id = data.cloudflare_zone.sonagi_space.account_id
}

# atelier.sonagi.space / code.sonagi.space를 Pages custom domain으로 직접 연결한다.
# 현재는 sonagi-pages-router Worker의 custom domain이 AAAA 100:: 레코드를 소유하고
# 있으므로, Worker route를 제거한 뒤에만 apply할 수 있다.
resource "cloudflare_record" "atelier" {
  provider = cloudflare.dns
  zone_id  = local.zone_id
  name     = "atelier"
  type     = "CNAME"
  content  = "sonagi-portfolio.pages.dev"
  proxied  = true
  comment  = "OPS-20: atelier Pages custom domain"
}

resource "cloudflare_record" "code" {
  provider = cloudflare.dns
  zone_id  = local.zone_id
  name     = "code"
  type     = "CNAME"
  content  = "sonagi-code.pages.dev"
  proxied  = true
  comment  = "OPS-20: code Pages custom domain"
}


