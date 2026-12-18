# Vérifie l’état complet de la connectivité du homelab : session Tailscale,
# IP sur l’interface Tailscale, gateway, DNS Pi-hole, accès LAN, SSH gateway
# et SSH de l’hôte Razer. Affiche des diagnostics actionnables et renvoie
# 0 si tout est opérationnel, 1 si au moins un point nécessite une vérification.
tscheck() {
  local kazi_ts="${KAZI_TS:-100.64.0.10}"
  local razer_lan="${RAZER_LAN:-192.168.50.20}"
  local pihole_lan="${PIHOLE_LAN:-192.168.50.10}"
  local subnet_prefix="${pihole_lan%.*}"
  local ok=0
  local pihole_ok=0
  local razer_ping_ok=0

  echo "=== Vérification Tailscale ==="

  local status_out rc
  status_out=$(tailscale status 2>&1)
  rc=$?

  if [[ "$rc" -ne 0 ]]; then
    echo "❌ Tailscale CLI en erreur (code $rc) : $status_out"
    echo "   -> Vérifie le service Tailscale ou lance : tailscale up --accept-routes"
    ok=1
  elif echo "$status_out" | grep -qiE "tailscale is stopped|logged out|(^|[[:space:]])offline([[:space:]]|$)"; then
    echo "❌ Session Tailscale inactive ou hors ligne."
    echo "   -> Relance avec : tailscale up --accept-routes"
    ok=1
  else
    echo "✅ Session Tailscale active."
  fi

  if command -v ifconfig >/dev/null 2>&1 && ifconfig | grep -qE "inet 100\."; then
    local ts_ip
    ts_ip=$(ifconfig | awk '/inet 100\./ {print $2; exit}')
    echo "✅ Interface Tailscale active ($ts_ip)."
  else
    echo "❌ Aucune IP 100.x.x.x détectée sur les interfaces réseau."
    ok=1
  fi

  if ping -c 1 -W 2000 "$kazi_ts" >/dev/null 2>&1; then
    echo "✅ Gateway ($kazi_ts) joignable via Tailscale."
  else
    echo "❌ Gateway ($kazi_ts) ne répond pas au ping."
    ok=1
  fi

  if command -v dig >/dev/null 2>&1; then
    local blocked_ip
    blocked_ip=$(dig @"$pihole_lan" doubleclick.net +short +time=2 +tries=1 2>/dev/null | tail -n 1)
    if [[ "$blocked_ip" == "0.0.0.0" ]]; then
      echo "✅ DNS sinkhole ($pihole_lan) actif (0.0.0.0)."
      pihole_ok=1
    elif [[ -n "$blocked_ip" ]]; then
      echo "⚠️ DNS ($pihole_lan) a répondu ($blocked_ip) sans sinkhole."
      pihole_ok=1
    else
      echo "❌ Pas de réponse DNS de $pihole_lan (vérifie la route ${subnet_prefix}.0/24)."
      ok=1
    fi
  fi

  if ping -c 1 -W 2000 "$razer_lan" >/dev/null 2>&1; then
    razer_ping_ok=1
    echo "✅ Sous-réseau accessible (ping OK vers $razer_lan)."
  elif [[ "$pihole_ok" -eq 1 ]]; then
    echo "💤 Hôte ($razer_lan) probablement en veille (LAN/DNS OK)."
    echo "   -> Utilise 'razer' (WoL + SSH) ou 'rwol' (WoL seul)."
  else
    echo "❌ Impossible de joindre $razer_lan (vérifie --accept-routes ou les routes)."
    ok=1
  fi

  local kazi_target="$kazi_ts"
  if ! nc -z -G 2 "$kazi_target" 22 </dev/null >/dev/null 2>&1; then
    kazi_target="$pihole_lan"
  fi
  if nc -z -G 2 "$kazi_target" 22 </dev/null >/dev/null 2>&1; then
    echo "✅ Gateway SSH OK ($kazi_target:22)."
  else
    echo "❌ Gateway SSH injoignable ($kazi_ts / $pihole_lan)."
    ok=1
  fi

  if nc -z -G 2 "$razer_lan" 22 </dev/null >/dev/null 2>&1; then
    echo "✅ Hôte SSH OK ($razer_lan:22)."
  elif [[ "$razer_ping_ok" -eq 1 ]]; then
    echo "⚠️ Hôte répond au ping mais port 22 fermé sur $razer_lan."
    ok=1
  else
    echo "💤 Hôte SSH injoignable sur $razer_lan (veille ou hors ligne)."
  fi

  echo "========================================="
  if [[ "$ok" -eq 0 ]]; then
    echo "✅ Réseau prêt."
    return 0
  fi
  echo "⚠️ Points à vérifier."
  return 1
}