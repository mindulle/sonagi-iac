# 도메인 지도 — 생태계 표면

`sonagi.space`의 공개 표면과 내부 이름을 구분한다. 에이전트는 이 문서를 기준으로 저장소·도메인을 판단한다.

## 공개 표면

| 역할 | 도메인 | 호스팅 | 저장소 | Plane |
| --- | --- | --- | --- | --- |
| 쇼룸 / atelier | `atelier.sonagi.space` | Cloudflare Pages `sonagi-atelier` (direct CNAME) | `sonagi-atelier` | `PORT` |
| 실험 / demo | `demo.sonagi.space` | Cloudflare Workers `sonagi-demo` | `sonagi-demo` | `DEMO` |
| 격리 IDE / ide | `ide.sonagi.space` | Cloudflare Access(Google IdP) + NPM → `mindullemonitor2` 격리 Docker code-server `100.69.255.15:8795` (AI 0%) | `sonagi-code` (공개 GitHub 저장소) | `PLAY` |
| 정원 / blog | `blog.sonagi.space` | Vercel (Next.js) | `blog-sonagi-space` | `BLOG` |
| MDS / design | `design.sonagi.space` | Cloudflare Pages `sonagi-design-system` | `sonagi-design-system` | `MDS` |

- 구 `portfolio.sonagi.space`는 `atelier.sonagi.space`로 **308**이다. 경로와 쿼리를 보존한다.
- `code.sonagi.space`는 2026-12-25 퇴역(410 Gone)했다. Cloudflare Pages `sonagi-code` custom domain과 DNS CNAME을 제거했고, `mindulle/sonagi-code` GitHub 저장소는 StackBlitz/CodeSandbox·Academic GitHub Pages(`mindulle.github.io/sonagi-code`) 링크 보존을 위해 공개 유지한다.
- 구 `play.sonagi.space`(빈 Default Site)는 2026-12-25 퇴역(410 Gone)했다.
- `sonagi.space`·`www.sonagi.space`는 마케팅 사이트 자리다. 2026-12-01 기준으로는 NPM 기본 페이지가 뜬다.
- `lab.sonagi.space`는 공개 실험 사이트가 아니다. `*.lab.sonagi.space`는 내부 서비스 split-DNS 별칭이다.

## DNS 구조

- Cloudflare zone: `sonagi.space`
- `terraform/cloudflare`가 zone data, Zero Trust Access, atelier CNAME, portfolio→atelier 308 Redirect Rule을 관리한다. `cloudflare_record.code`는 퇴역으로 제거했다(적용은 소유자 terraform apply).
- `*.sonagi.space` 와일드카드는 `sonagi-main` 터널을 타고 NPM으로 간다. `atelier`·`portfolio`·`demo`처럼 개별 레코드가 있는 호스트는 그 레코드가 우선한다. `ide.sonagi.space`는 와일드카드 터널 -> NPM -> `100.69.255.15:8795` 경로이며 Cloudflare Access(Google IdP) + 2차 code-server 인증으로 보호되는 소유자 전용 표면이다(fail-closed 302/403).
- `atelier`는 Pages custom domain + proxied CNAME이다. `sonagi-pages-router` Worker는 제거됐다. `code.sonagi.space`·`play.sonagi.space`는 NPM 410 Gone 호스트로 폐쇄했고 재도입하지 않는다.
- Pages custom domain은 zone에 CNAME이 있어야 활성화된다. Terraform이 CNAME을 만들고 Pages API가 도메인을 검증한다.
- apply 토큰은 `sonagi-ops-terraform` account token이다. `Zone:DNS:Write`, `Zone:Read`, `Zone:Dynamic URL Redirects:Write`, `Account:Access Apps/Policies:Write`, `Account:Account Rulesets:Write` 권한을 가진다.
- `terraform/cloudflare`는 backend가 없는 로컬 state다. state를 가진 머신에서만 apply한다.
- 구 Pages 프로젝트 `sonagi-portfolio`는 롤백용으로 30일 유지한다. `portfolio.sonagi.space` 도메인만 남아 있고, zone 308이 먼저 매칭되어 실제 트래픽은 받지 않는다.
- 로컬 체크아웃 경로는 스크립트 호환을 위해 `/home/ubuntu/sonagi-portfolio`, `/home/ubuntu/sonagi-playgrounds`를 유지한다.

## 308 리다이렉트

- `portfolio.sonagi.space` → `atelier.sonagi.space` 308은 zone-level Redirect Rule(`terraform/cloudflare/redirects.tf`)이 처리한다.
- 경로와 쿼리를 그대로 보존한다.
- `sonagi-atelier` 저장소의 `_worker.js`는 제거했다. 308은 이제 zone rule만 처리한다.

## 검증

- `atelier.sonagi.space` 200, `portfolio.sonagi.space` 308, `demo.sonagi.space` 200, `ide.sonagi.space` 302(Cloudflare Access 리다이렉트), `code.sonagi.space` 410, `play.sonagi.space` 410.
- `code.sonagi.space`/`play.sonagi.space`는 이전 JupyterLite·Default Site 콘텐츠를 더 이상 제공하지 않는다(410 Gone).
