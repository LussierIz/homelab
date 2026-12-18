# Suspend le serveur Razer à distance et, si disponible, 
#active temporairement son accès Wake-on-LAN via l'hôte Kazi.
sleeprazer() {
  setopt local_options no_notify no_monitor

  local kazi_user="${KAZI_USER:-kazi}"
  local kazi_ts="${KAZI_TS:-}"
  local kazi_lan="${KAZI_LAN:-${PIHOLE_LAN:-}}"
  local razer_host="${RAZER_HOST:-razer}"
  local target_host=""

  if _ts_is_active && [[ -n "$kazi_ts" ]]; then
    target_host="$kazi_ts"
  elif [[ -n "$kazi_lan" ]]; then
    target_host="$kazi_lan"
  fi

  if [[ -n "$target_host" ]]; then
    ssh -n -o BatchMode=yes -o ConnectTimeout=3 \
      "${kazi_user}@${target_host}" \
      "touch /tmp/kazi_wol_active" </dev/null >/dev/null 2>&1 || true
  fi

  if ssh -n -o BatchMode=yes -o ConnectTimeout=5 \
    "$razer_host" "nohup systemctl suspend >/dev/null 2>&1 &" </dev/null >/dev/null 2>&1; then
    print "Commande de mise en veille envoyée à ${razer_host}."
  else
    print -u2 "Échec de l'envoi de la mise en veille à ${razer_host}."
    return 1
  fi
}