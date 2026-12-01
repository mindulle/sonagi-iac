# sonagi-pages-router

`atelier.sonagi.space`와 `code.sonagi.space`를 각각 `sonagi-portfolio.pages.dev`와 `sonagi-code.pages.dev`로 프록시하는 임시 Worker다.

## 왜 필요한가

Cloudflare Pages custom domain은 zone에 CNAME이 있어야 활성화된다. `*.sonagi.space` 와일드카드가 있는 상태에서 Pages API는 CNAME을 자동 생성하지 않았고, 현재 Wrangler OAuth 토큰에는 Zone DNS 편집 권한이 없다.
Workers custom domain은 DNS 레코드를 자동 생성하므로, 공개 호스트를 Worker가 소유하고 Pages production 배포로 프록시한다.

## 배포

```bash
cd workers/pages-router
npx --yes wrangler@latest deploy
```

## 나중에 되돌리기

Zone DNS 편집 권한이 생기면:

1. `atelier` CNAME → `sonagi-portfolio.pages.dev`, `code` CNAME → `sonagi-code.pages.dev`를 만든다.
2. Pages 프로젝트에 두 도메인을 custom domain으로 다시 붙인다.
3. 이 Worker의 custom domain을 제거하고 Worker를 삭제한다.

`portfolio.sonagi.space` → `atelier.sonagi.space` 308은 `sonagi-portfolio/_worker.js`가 처리하므로 이 Worker와 무관하다.
