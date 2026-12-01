# portfolio.sonagi.space → atelier.sonagi.space 308.
#
# zone-level Redirect Rule이 처리한다. Pages advanced mode의 `_worker.js`는
# 제거됐고, 경로·쿼리는 그대로 보존한다.
resource "cloudflare_ruleset" "portfolio_to_atelier" {
  zone_id = local.zone_id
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
