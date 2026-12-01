# portfolio.sonagi.space → atelier.sonagi.space 308.
#
# 지금은 sonagi-portfolio/_worker.js가 처리한다. zone-level Redirect Rule로
# 옮기면 Pages advanced mode와 무관하게 동작하고, 경로·쿼리를 그대로 보존한다.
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
