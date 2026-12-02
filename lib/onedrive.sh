# shellcheck shell=bash
# lib/onedrive.sh — the OneDrive specific half of omarchy-onedrive.
#
# Knows about: the `onedrive` backend, Microsoft's sign-in and OneDrive quota.
# rclone's built-in Microsoft client is fine for OneDrive (no retirement, no
# shared-quota problem like Google's), so there is no "own client" step.
# Everything else is in lib/common.sh.

CLI_NAME="omarchy-onedrive"
PROVIDER_ID="onedrive"
DISPLAY_NAME="OneDrive"
BACKEND_TYPE="onedrive"
DEFAULT_REMOTE="onedrive"
DEFAULT_MOUNTPOINT="$HOME/OneDrive"
DEFAULT_SERVICE="rclone-onedrive"

: "${REPO_URL:=https://github.com/zapedge/omarchy-onedrive}"
ONEDRIVE_API_PROBE_URL="https://graph.microsoft.com/v1.0/"

provider_network_ok() {
  # Any HTTP answer (even 401) proves we can reach Microsoft Graph.
  curl -sS -m 5 -o /dev/null -w '%{http_code}' "$ONEDRIVE_API_PROBE_URL" 2>/dev/null | grep -qE '^[1-5][0-9][0-9]$'
}

# OneDrive needs no own OAuth client: always report "own credentials" so the
# widget never shows the shared-client warning. Keep the jq twin in step.
PROVIDER_OWN_CLIENT_JQ='true'
provider_own_credentials() { return 0; }
provider_offer_credentials() { :; }

provider_reconnect_intro() {
  say "$(t onedrive.auth.1)"
  say ""
}

provider_quota_json() {
  timeout 45 rclone about "$REMOTE:" --json 2>/dev/null || printf '{}'
}

# Create the remote (when missing), then run Microsoft's sign-in in the browser.
provider_create_remote() {
  if ! remote_exists; then
    rclone config create "$REMOTE" "$BACKEND_TYPE" --non-interactive >/dev/null 2>&1
  fi
  secure_rclone_conf

  title "$(t onedrive.auth.title)"
  say "$(t onedrive.auth.1)"
  say "$(t onedrive.auth.2)"
  say "$(t onedrive.auth.3)"
  say ""
  if ! interactive; then die "$(t onedrive.auth.nonInteractive "$REMOTE")"; fi
  rclone config reconnect "$REMOTE:" --auto-confirm </dev/tty >/dev/null || die "$(t onedrive.auth.failed "$REMOTE")"
  if remote_token_ok; then ok "$(t onedrive.auth.ok "$REMOTE")"; else die "$(t onedrive.auth.verifyFailed "$REMOTE")"; fi
}
