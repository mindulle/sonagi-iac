# 도메인 지도 — 생태계 표면

`sonagi.space`의 공개 표면과 내부 이름을 구분한다. 에이전트는 이 문서를 기준으로 저장소·도메인을 판단한다.

## 공개 표면

| 역할 | 도메인 | 호스팅 | 저장소 | Plane |
| --- | --- | --- | --- | --- |
| 쇼룸 / atelier | `atelier.sonagi.space` | Cloudflare Pages `sonagi-portfolio` | `sonagi-portfolio` | `PORT` |
| 실험 / demo | `demo.sonagi.space` | Cloudflare Workers `sonagi-demo` | `sonagi-demo` | `DEMO` |
| 코드 / code | `code.sonagi.space` | Cloudflare Pages `sonagi-code` | `sonagi-playgrounds` | `PLAY` |
| 정원 / blog | `blog.sonagi.space` | Vercel (Next.js) | `blog-sonagi-space` | `BLOG` |
| MDS / design | `design.sonagi.space` | Cloudflare Pages `sonagi-design-system` | `sonagi-design-system` | `MDS` |

- 구 `portfolio.sonagi.space`는 `atelier.sonagi.space`로 **308**이다. 경로와 쿼리를 보존한다.
- `sonagi.space`·`www.sonagi.space`는 마케팅 사이트 자리다. 2026-12-01 기준으로는 NPM 기본 페이지가 뜬다.
- `lab.sonagi.space`는 공개 실험 사이트가 아니다. `*.lab.sonagi.space`는 내부 서비스 split-DNS 별칭이다.

## DNS 구조

- Cloudflare zone: `sonagi.space`
- `terraform/cloudflare`는 현재 zone data(`cloudflare_zone.sonagi_space`)와 Zero Trust 리소스만 관리한다. DNS 레코드와 Redirect Rules는 코드에 없다.
- `*.sonagi.space` 와일드카드는 `sonagi-main` 터널을 타고 NPM 기본 페이지로 간다. `portfolio`·`demo`처럼 개별 레코드가 있는 호스트는 그 레코드가 우선한다.
- `atelier`·`code`는 Pages custom domain으로 붙인다. Pages API는 와일드카드가 있는 zone에서 CNAME을 자동 생성하지 않으므로, 아래 레코드를 명시적으로 만들어야 한다.

```hcl
resource "cloudflare_record" "atelier" {
  zone_id = data.cloudflare_zone.sonagi_space.id
  name    = "atelier"
  type    = "CNAME"
  content = "sonagi-portfolio.pages.dev"
  proxied = true
}

resource "cloudflare_record" "code" {
  zone_id = data.cloudflare_zone.sonagi_space.id
  name    = "code"
  type    = "CNAME"
  content = "sonagi-code.pages.dev"
  proxied = true
}
```

## 308 리다이렉트

현재 `portfolio.sonagi.space` → `atelier.sonagi.space` 308은 `sonagi-portfolio/_worker.js`(Pages advanced mode)가 처리한다.
경로와 쿼리를 그대로 보존한다.

장기적으로는 zone-level Redirect Rule이 맞다. 아래 리소스를 `terraform/cloudflare`에 추가하고, 적용 후 `_worker.js`의 리다이렉트를 제거한다.

```hcl
resource "cloudflare_ruleset" "portfolio_to_atelier" {
  zone_id = data.cloudflare_zone.sonagi_space.id
  name    = "portfolio.sonagi.space to atelier.sonagi.space"
  kind    = "zone"
  phase   = "http_request_dynamic_redirect"

  rules {
    action      = "redirect"
    description = "Permanent redirect to the atelier canonical host"
    enabled     = true
    expression  = "(http.host eq \"portfolio.sonagi.space\")"

    action_parameters {
      from_value {
        status_code = 308
        target_url {
          expression = "concat(\"https://atelier.sonagi.space\", http.request.uri.path)"
        }
        preserve_query_string = true
      }
    }
  }
}
```

적용 전 확인:

- `CLOUDFLARE_API_TOKEN`에 Zone:DNS:Edit, Zone:Rulesets:Edit 권한이 필요하다.
- `terraform/cloudflare`는 backend가 없는 로컬 state다. state를 가진 머신에서만 apply한다.
- 기존 zone에 Single Redirect/Bulk Redirect가 있는지 먼저 확인한다. 규칙 순서에 따라 먼저 매칭되는 규칙이 이긴다.
