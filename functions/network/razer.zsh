# Se connecte au Razer par SSH, et le démarre par Wake-on-LAN si nécessaire.
# Utilise le réseau Tailscale de Kazi en priorité, puis son adresse LAN.

razer() {
  local kazi_ts_ip="${KAZI_TS:-}"
  local kazi_lan_ip="${KAZI_LAN:-${PIHOLE_LAN:-}}"
  local kazi_user="${KAZI_USER:-kazi}"
  local razer_ip="${RAZER_LAN:-${RAZER_IP:-}}"
  local razer_host="${RAZER_HOST:-razer}"
  local mac_razer="${RAZER_MAC:-}"
  local max_wait="${RAZER_WOL_TIMEOUT:-35}"
  local elapsed=0

  if [[ -z "$razer_ip" ]]; then
    echo "RAZER_LAN non définie (ex. export RAZER_LAN=\"192.168.50.20\")." >&2
    return 1
  fi

  if nc -z -G 1 "$razer_ip" 22 </dev/null >/dev/null 2>&1; then
    echo "-> Razer déjà actif ($razer_ip:22). Connexion SSH directe..."
  else
    if [[ -z "$mac_razer" ]]; then
      echo "RAZER_MAC non définie pour le Wake-on-LAN." >&2
      return 1
    fi

    local wol_cmd="touch /tmp/kazi_wol_active && wakeonlan ${mac_razer}"
    local target_ip=""
    local mode_label=""

    if _ts_is_active && [[ -n "$kazi_ts_ip" ]]; then
      target_ip="$kazi_ts_ip"
      mode_label="Kazi Tailscale ($kazi_ts_ip)"
    elif [[ -n "$kazi_lan_ip" ]]; then
      target_ip="$kazi_lan_ip"
      mode_label="Kazi LAN ($kazi_lan_ip)"
    else
      echo "Aucune IP Kazi définie (KAZI_TS ou KAZI_LAN / PIHOLE_LAN)." >&2
      return 1
    fi

    echo "-> [WoL] Envoi du paquet Wake-on-LAN via ${mode_label}..."
    ssh -n -o BatchMode=yes -o ConnectTimeout=3 -o StrictHostKeyChecking=accept-new \
      "${kazi_user}@${target_ip}" "$wol_cmd" || return 1

    echo "-> Attente du port SSH (22) sur le Razer ($razer_ip)..."
    while ! nc -z -G 1 "$razer_ip" 22 </dev/null >/dev/null 2>&1; do
      if (( elapsed >= max_wait )); then
        echo ""
        echo "x Timeout (${max_wait}s) : le port 22 du Razer ne répond pas."
        return 1
      fi
      printf "."
      sleep 1
      ((elapsed += 1))
    done
    echo " prêt (${elapsed}s) !"
  fi

  ssh -o ConnectTimeout=3 -o ServerAliveInterval=10 -o ServerAliveCountMax=2 "$razer_host"
}