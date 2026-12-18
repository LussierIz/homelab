# Quitte la session tmux courante si elle existe, sinon ferme le shell.
exitall() {
  if [[ -n "$TMUX" ]]; then
    local session_name
    session_name=$(tmux display-message -p '#S')
    tmux kill-session -t "$session_name"
  else
    exit
  fi
}