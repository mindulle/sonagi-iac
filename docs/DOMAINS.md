# 도메인 지도 — 생태계 표면

`sonagi.space`의 공개 표면과 내부 이름을 구분한다. 에이전트는 이 문서를 기준으로 저장소·도메인을 판단한다.

## 공개 표면

| 역할 | 도메인 | 호스팅 | 저장소 | Plane |
| --- | --- | --- | --- | --- |
| 쇼룸 / atelier | `atelier.sonagi.space` | Cloudflare Pages `sonagi-portfolio` (direct CNAME) | `sonagi-portfolio` | `PORT` |
| 실험 / demo | `demo.sonagi.space` | Cloudflare Workers `sonagi-demo` | `sonagi-demo` | `DEMO` |
| 코드 / code | `code.sonagi.space` | Cloudflare Pages `sonagi-code` (direct CNAME) | `sonagi-playgrounds` | `PLAY` |
| 정원 / blog | `blog.sonagi.space` | Vercel (Next.js) | `blog-sonagi-space` | `BLOG` |
| MDS / design | `design.sonagi.space` | Cloudflare Pages `sonagi-design-system` | `sonagi-design-system` | `MDS` |

- 구 `portfolio.sonagi.space`는 `atelier.sonagi.space`로 **308**이다. 경로와 쿼리를 보존한다.
- `sonagi.space`·`www.sonagi.space`는 마케팅 사이트 자리다. 2026-12-01 기준으로는 NPM 기본 페이지가 뜬다.
- `lab.sonagi.space`는 공개 실험 사이트가 아니다. `*.lab.sonagi.space`는 내부 서비스 split-DNS 별칭이다.

## DNS 구조

- Cloudflare zone: `sonagi.space`
- `terraform/cloudflare`가 zone data, Zero Trust Access, atelier/code CNAME, portfolio→atelier 308 Redirect Rule을 관리한다.
- `*.sonagi.space` 와일드카드는 `sonagi-main` 터널을 타고 NPM 기본 페이지로 간다. `atelier`·`code`·`portfolio`·`demo`처럼 개별 레코드가 있는 호스트는 그 레코드가 우선한다.
- `atelier`·`code`는 Pages custom domain + proxied CNAME이다. `sonagi-pages-router` Worker는 제거됐다.
- Pages custom domain은 zone에 CNAME이 있어야 활성화된다. Terraform이 CNAME을 만들고 Pages API가 도메인을 검증한다.
- apply 토큰은 `sonagi-ops-terraform` account token이다. `Zone:DNS:Write`, `Zone:Read`, `Zone:Dynamic URL Redirects:Write`, `Account:Access Apps/Policies:Write`, `Account:Account Rulesets:Write` 권한을 가진다.
- `terraform/cloudflare`는 backend가 없는 로컬 state다. state를 가진 머신에서만 apply한다.

## 308 리다이렉트

- `portfolio.sonagi.space` → `atelier.sonagi.space` 308은 zone-level Redirect Rule(`terraform/cloudflare/redirects.tf`)이 처리한다.
- 경로와 쿼리를 그대로 보존한다.
- `sonagi-portfolio/_worker.js`의 같은 리다이렉트는 아직 남아 있지만, zone rule이 먼저 매칭되어 실제로는 도달하지 않는다. 후속 PR에서 제거한다.

## 검증

- `atelier.sonagi.space` 200, `code.sonagi.space` 200, `portfolio.sonagi.space` 308, `demo.sonagi.space` 200.
- `code`는 전환 전 콘텐츠 해시와 동일한 것을 확인했다.
