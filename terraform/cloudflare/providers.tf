terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.0"
    }
  }
}

provider "cloudflare" {
  # API Token은 보안을 위해 환경변수(CLOUDFLARE_API_TOKEN)로 주입받습니다.
}

# DNS 레코드 전용 provider. 기존 IaC 토큰은 Zero Trust/Access만 다루고
# Zone:DNS:Edit 권한이 없어서, DNS 편집 토큰을 별칭으로 분리한다.
provider "cloudflare" {
  alias     = "dns"
  api_token = var.cloudflare_dns_api_token
}
