// Public surface router for the Sonagi ecosystem.
//
// Cloudflare Pages custom domains need a CNAME. The current Wrangler OAuth
// token has pages:write but no zone DNS edit, so Pages cannot create the
// records when the zone already has a wildcard. Workers custom domains do
// create their DNS record, so this Worker owns the public hostnames until a
// DNS-scoped token is available and the Pages CNAMEs can be created.
const ORIGINS = {
  'atelier.sonagi.space': 'sonagi-portfolio.pages.dev',
  'code.sonagi.space': 'sonagi-code.pages.dev',
};

export default {
  async fetch(request) {
    const url = new URL(request.url);
    const origin = ORIGINS[url.hostname];
    if (!origin) {
      return new Response('Not found', { status: 404 });
    }

    const upstream = new URL(request.url);
    upstream.protocol = 'https:';
    upstream.hostname = origin;

    const headers = new Headers(request.headers);
    headers.delete('host');

    return fetch(upstream.toString(), {
      method: request.method,
      headers,
      body: request.body,
      redirect: 'manual',
    });
  },
};
