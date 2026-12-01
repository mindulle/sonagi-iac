# chat.sonagi.space Zero Trust Access.
#
# 이 리소스들은 state에는 있었지만 config에서 빠져 있었다. 그대로 apply하면
# Open Web UI Access 앱과 정책이 삭제되므로, state와 같은 값으로 복원한다.
resource "cloudflare_zero_trust_access_application" "opencode_ui" {
  account_id = local.account_id

  name             = "Open Web UI"
  domain           = "chat.sonagi.space"
  type             = "self_hosted"
  session_duration = "730h"

  app_launcher_visible         = true
  allow_authenticate_via_warp  = false
  auto_redirect_to_identity    = false
  enable_binding_cookie        = false
  http_only_cookie_attribute   = false
  options_preflight_bypass     = false
  service_auth_401_redirect    = false
  skip_app_launcher_login_page = false
  skip_interstitial            = false

  tags = []
}

resource "cloudflare_zero_trust_access_policy" "opencode_policy" {
  account_id     = local.account_id
  application_id = cloudflare_zero_trust_access_application.opencode_ui.id

  name       = "Allow Sonagi Dev"
  decision   = "allow"
  precedence = 1

  approval_required              = false
  isolation_required             = false
  purpose_justification_required = false

  include {
    email = ["sonagi.dev@gmail.com"]
  }
}
