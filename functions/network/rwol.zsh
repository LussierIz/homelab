# rwol — Envoie un paquet Wake-on-LAN à la machine Razer via le réseau local ou Tailscale.
# Utilise RAZER_MAC, puis tente Kazi via KAZI_TS ou KAZI_LAN/PIHOLE_LAN, avec KAZI_USER si configuré.
rwol() {
  local mac_razer="${RAZER_MAC:-}"
  local kazi_user="${KAZI_USER:-kazi}"
  local kazi_ts="${KAZI_TS:-}"
  local kazi_lan="${KAZI_LAN:-${PIHOLE_LAN:-}}"

  if [[ -z "$mac_razer" ]]; then
    echo "RAZER_MAC non définie (ex. export RAZER_MAC=\"02:00:00:00:00:20\")." >&2
    return 1
  fi

  local wol_cmd="touch /tmp/kazi_wol_active && wakeonlan ${mac_razer}"
  local target_host=""
  local mode_label=""

  if _ts_is_active && [[ -n "$kazi_ts" ]]; then
    target_host="$kazi_ts"
    mode_label="Tailscale (Kazi)"
  elif [[ -n "$kazi_lan" ]]; then
    target_host="$kazi_lan"
    mode_label="LAN (Kazi)"
  else
    echo "Aucune cible Kazi définie (KAZI_TS ou KAZI_LAN / PIHOLE_LAN)." >&2
    return 1
  fi

  if ssh -n -o BatchMode=yes -o ConnectTimeout=3 "${kazi_user}@${target_host}" "$wol_cmd" </dev/null; then
    echo "Paquet WoL envoyé via ${mode_label}."
  else
    echo "Échec de l'envoi du paquet WoL via ${mode_label}." >&2
    return 1
  fi
}