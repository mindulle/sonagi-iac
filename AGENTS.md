# sonagi-iac — infrastructure source of truth

## 공개 표면

| 역할 | 도메인 | 저장소 | Plane |
| --- | --- | --- | --- |
| 쇼룸 / atelier | atelier.sonagi.space | sonagi-portfolio | PORT |
| 실험 / demo | demo.sonagi.space | sonagi-demo | DEMO |
| 코드 / code | code.sonagi.space | sonagi-playgrounds | PLAY |
| 정원 / blog | blog.sonagi.space | blog-sonagi-space | BLOG |
| MDS / design | design.sonagi.space | sonagi-design-system | MDS |

- 구 `portfolio.sonagi.space`는 `atelier.sonagi.space`로 308이다.
- `sonagi.space`·`www.sonagi.space`는 별도 마케팅 사이트 자리다. 현재는 NPM 기본 페이지다.

## DNS 규칙

- Cloudflare zone은 `sonagi.space`. `terraform/cloudflare`는 zone data와 Zero Trust만 관리하고, DNS 레코드·Redirect Rules는 아직 코드에 없다.
- `*.sonagi.space` 와일드카드는 `sonagi-main` 터널을 타고 NPM 기본 페이지로 간다. 개별 호스트 레코드가 있으면 그쪽이 우선한다.
- `lab.sonagi.space`는 내부 서비스용이다. `*.lab.sonagi.space`는 n8n·bi·pr-agent·cdn·langfuse 등 split-DNS 별칭으로 쓰인다. 공개 사이트에 쓰지 않는다.
- 새 공개 서브도메인은 Pages/Worker custom domain으로 붙이고, 와일드카드를 지우지 않는다.

자세한 내용은 `docs/DOMAINS.md`.
