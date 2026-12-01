data "cloudflare_zone" "sonagi_space" {
  name = "sonagi.space"
}

locals {
  zone_id    = data.cloudflare_zone.sonagi_space.id
  account_id = data.cloudflare_zone.sonagi_space.account_id
}

# atelier.sonagi.space / code.sonagi.space를 Pages custom domain으로 직접 연결한다.
# atelier는 sonagi-atelier, code는 sonagi-code Pages 프로젝트를 가리킨다.
resource "cloudflare_record" "atelier" {
  zone_id = local.zone_id
  name    = "atelier"
  type    = "CNAME"
  content = "sonagi-atelier.pages.dev"
  proxied = true
  comment = "OPS-20: atelier Pages custom domain"
}

resource "cloudflare_record" "code" {
  zone_id = local.zone_id
  name    = "code"
  type    = "CNAME"
  content = "sonagi-code.pages.dev"
  proxied = true
  comment = "OPS-20: code Pages custom domain"
}


