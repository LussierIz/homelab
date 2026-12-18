# Transfère un fichier de configuration OpenVPN vers le serveur distant.
# Usage : ovpn-send [chemin_ou_nom.ovpn]
# Si aucun fichier n'est fourni, sélectionne le fichier .ovpn le plus récent
# du dossier OVPN_DOWNLOADS_DIR (par défaut : ~/Downloads).
ovpn-send() {
  emulate -L zsh
  setopt local_options err_exit no_unset pipe_fail

  local razer_user="${RAZER_USER:-}"
  local razer_host="${RAZER_LAN:-${RAZER_IP:-${RAZER_HOST:-}}}"
  local razer_port="${RAZER_SSH_PORT:-22}"
  local remote_dir="${OVPN_REMOTE_DIR:-htb/vpn}"
  local downloads_dir="${OVPN_DOWNLOADS_DIR:-$HOME/Downloads}"
  local ovpn_file=""

  if [[ -z "$razer_host" ]]; then
    print -u2 "Erreur : RAZER_LAN (ou RAZER_HOST) non définie."
    return 1
  fi

  if (( $# >= 1 )); then
    ovpn_file="$1"
    if [[ "$ovpn_file" != /* && ! -f "$ovpn_file" ]]; then
      ovpn_file="$downloads_dir/$ovpn_file"
    fi
  else
    local -a matches
    matches=("$downloads_dir"/*.ovpn(N.Om[1]))
    ovpn_file="${matches[1]:-}"
  fi

  if [[ -z "$ovpn_file" || ! -f "$ovpn_file" ]]; then
    print -u2 "Erreur : aucun fichier .ovpn trouvé (vérifié : ${ovpn_file:-$downloads_dir/*.ovpn})."
    return 1
  fi

  local target_spec
  if [[ -n "$razer_user" ]]; then
    target_spec="${razer_user}@${razer_host}"
  else
    target_spec="$razer_host"
  fi

  print "Transfert de : $ovpn_file"
  print "Destination  : ${target_spec}:${remote_dir}/"

  ssh -p "$razer_port" -o ConnectTimeout=10 "$target_spec" "mkdir -p -- $(printf '%q' "$remote_dir")"
  scp -P "$razer_port" -o ConnectTimeout=10 "$ovpn_file" "${target_spec}:${remote_dir}/"

  print "Transfert terminé."
}