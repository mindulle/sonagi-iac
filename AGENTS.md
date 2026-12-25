# sonagi-iac — infrastructure source of truth

## 공개 표면

| 역할 | 도메인 | 저장소 | Plane |
| --- | --- | --- | --- |
| 쇼룸 / atelier | atelier.sonagi.space | sonagi-atelier | PORT |
| 실험 / demo | demo.sonagi.space | sonagi-demo | DEMO |
| 격리 IDE / ide | ide.sonagi.space (Cloudflare Access) | sonagi-code (공개 저장소) | PLAY |
| 정원 / blog | blog.sonagi.space | blog-sonagi-space | BLOG |
| MDS / design | design.sonagi.space | sonagi-design-system | MDS |

- 구 `portfolio.sonagi.space`는 `atelier.sonagi.space`로 308이다.
- `code.sonagi.space`(Cloudflare Pages `sonagi-code` custom domain/DNS)와 `play.sonagi.space`(빈 Default Site)는 2026-12-25 퇴역(410 Gone)했다. `mindulle/sonagi-code` GitHub 저장소는 StackBlitz/CodeSandbox·Academic GitHub Pages 링크 보존을 위해 공개 유지한다.
- `ide.sonagi.space`는 Cloudflare Access(Google IdP) + 2차 code-server 인증이 필요한 소유자 전용 AI 0% 격리 IDE다. 오리진은 NPM 경유 `100.69.255.15:8795`이며 fail-closed(미인증 302/403)를 유지한다.
- `sonagi.space`·`www.sonagi.space`는 별도 마케팅 사이트 자리다. 현재는 NPM 기본 페이지다.

## DNS 규칙

- Cloudflare zone은 `sonagi.space`. `terraform/cloudflare`가 zone data, Zero Trust, atelier CNAME, portfolio→atelier 308 Redirect Rule을 관리한다. `cloudflare_record.code`는 퇴역으로 제거했고 `terraform.tfstate`는 apply로만 갱신한다.
- `*.sonagi.space` 와일드카드는 `sonagi-main` 터널을 타고 NPM 기본 페이지로 간다. 개별 호스트 레코드가 있으면 그쪽이 우선한다.
- `lab.sonagi.space`는 내부 서비스용이다. `*.lab.sonagi.space`는 n8n·bi·pr-agent·cdn·langfuse 등 split-DNS 별칭으로 쓰인다. 공개 사이트에 쓰지 않는다.
- 새 공개 서브도메인은 Pages/Worker custom domain으로 붙이고, 와일드카드를 지우지 않는다.
- `atelier`는 direct Pages CNAME(`sonagi-atelier.pages.dev`)이다. `sonagi-pages-router` Worker는 제거됐다. `code.sonagi.space`·`play.sonagi.space`는 NPM 410 Gone 호스트로 폐쇄하며 재도입하지 않는다.
- `ide.sonagi.space`는 Cloudflare Access 보호 공개 표면이다. 와일드카드 터널 -> NPM -> `100.69.255.15:8795`로 전달하며 Access 앱을 지우거나 우회 경로를 만들지 않는다.
- 구 Pages 프로젝트 `sonagi-portfolio`는 롤백용으로 30일 유지한다. `portfolio.sonagi.space` 도메인만 남아 있고 zone 308이 먼저 매칭된다.

자세한 내용은 `docs/DOMAINS.md`.
