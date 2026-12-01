# 도메인 지도 — 생태계 표면

`sonagi.space`의 공개 표면과 내부 이름을 구분한다. 에이전트는 이 문서를 기준으로 저장소·도메인을 판단한다.

## 공개 표면

| 역할 | 도메인 | 호스팅 | 저장소 | Plane |
| --- | --- | --- | --- | --- |
| 쇼룸 / atelier | `atelier.sonagi.space` | Workers `sonagi-pages-router` → Pages `sonagi-portfolio` | `sonagi-portfolio` | `PORT` |
| 실험 / demo | `demo.sonagi.space` | Cloudflare Workers `sonagi-demo` | `sonagi-demo` | `DEMO` |
| 코드 / code | `code.sonagi.space` | Workers `sonagi-pages-router` → Pages `sonagi-code` | `sonagi-playgrounds` | `PLAY` |
| 정원 / blog | `blog.sonagi.space` | Vercel (Next.js) | `blog-sonagi-space` | `BLOG` |
| MDS / design | `design.sonagi.space` | Cloudflare Pages `sonagi-design-system` | `sonagi-design-system` | `MDS` |

- 구 `portfolio.sonagi.space`는 `atelier.sonagi.space`로 **308**이다. 경로와 쿼리를 보존한다.
- `sonagi.space`·`www.sonagi.space`는 마케팅 사이트 자리다. 2026-12-01 기준으로는 NPM 기본 페이지가 뜬다.
- `lab.sonagi.space`는 공개 실험 사이트가 아니다. `*.lab.sonagi.space`는 내부 서비스 split-DNS 별칭이다.

## DNS 구조

- Cloudflare zone: `sonagi.space`
- `terraform/cloudflare`는 현재 zone data(`cloudflare_zone.sonagi_space`)와 Zero Trust 리소스만 관리한다. DNS 레코드와 Redirect Rules는 코드에 없다.
- `*.sonagi.space` 와일드카드는 `sonagi-main` 터널을 타고 NPM 기본 페이지로 간다. `portfolio`·`demo`처럼 개별 레코드가 있는 호스트는 그 레코드가 우선한다.
- `atelier`·`code`는 현재 `workers/pages-router`의 Worker custom domain이다. Workers custom domain은 DNS 레코드를 자동 생성하지만, Pages custom domain은 와일드카드가 있는 zone에서 CNAME을 자동 생성하지 않는다. 그래서 공개 호스트를 Worker가 소유하고 Pages production으로 프록시한다.
- Zone DNS 편집 토큰이 생기면 아래 CNAME을 만들고 Pages custom domain으로 되돌린 뒤 `sonagi-pages-router`를 제거한다.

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

## 현재 브리지

`workers/pages-router`가 `atelier.sonagi.space`와 `code.sonagi.space`를 각각 `sonagi-portfolio.pages.dev`와 `sonagi-code.pages.dev`로 프록시한다.
Worker custom domain이 DNS 레코드를 만들기 때문에 Pages CNAME 없이도 공개 도메인이 동작한다. 자세한 내용과 되돌리는 순서는 `workers/pages-router/README.md`에 있다.

## 308 리다이렉트

현재 `portfolio.sonagi.space` → `atelier.sonagi.space` 308은 `sonagi-portfolio/_worker.js`(Pages advanced mode)가 처리한다.
`portfolio.sonagi.space`는 Pages custom domain으로 유지하고, Worker는 `pages.dev` 호스트로만 받기 때문에 리다이렉트 루프가 없다. 경로와 쿼리를 그대로 보존한다.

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
