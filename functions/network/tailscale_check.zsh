# Vérifie si Tailscale est actif : contrôle d’abord l’état du daemon Tailscale,
# puis teste une connexion TCP sur le port 22 de la cible configurée si nécessaire.
_ts_is_active() {
  local ts_target="${TS_CHECK_IP:-${KAZI_TS:-}}"

  if command -v tailscale >/dev/null 2>&1; then
    local status_json
    if status_json=$(tailscale status --peers=false --json 2>/dev/null); then
      if printf '%s' "$status_json" | grep -q '"BackendState"[[:space:]]*:[[:space:]]*"Running"'; then
        return 0
      fi
    fi
  fi

  if [[ -n "$ts_target" ]] && command -v nc >/dev/null 2>&1; then
    if [[ "$(uname -s)" == "Darwin" ]]; then
      nc -z -G 1 "$ts_target" 22 >/dev/null 2>&1
      return $?
    fi
    nc -z -w 1 "$ts_target" 22 >/dev/null 2>&1
    return $?
  fi

  return 1
}