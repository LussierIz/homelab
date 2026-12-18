# Ouvre un projet Xcode du dossier courant ou recherche son nom sous $OX_SEARCH_ROOT.
ox() {
  local search_root="${OX_SEARCH_ROOT:-$HOME/Documents}"
  local project=""

  if [[ -z "${1:-}" ]]; then
    project=$(find . -maxdepth 1 -name "*.xcodeproj" -print -quit 2>/dev/null)
    if [[ -n "$project" ]]; then
      open -- "$project"
    else
      echo "Aucun projet .xcodeproj trouvé dans ce dossier."
      return 1
    fi
    return 0
  fi

  local target_name="$1"
  project=$(find . -maxdepth 2 -name "${target_name}.xcodeproj" -print -quit 2>/dev/null)
  if [[ -n "$project" ]]; then
    open -- "$project"
    return 0
  fi

  if [[ -d "$search_root" ]]; then
    project=$(find "$search_root" -maxdepth 3 -name "${target_name}.xcodeproj" -print -quit 2>/dev/null)
    if [[ -n "$project" ]]; then
      open -- "$project"
      return 0
    fi
  fi

  echo "Impossible de trouver le projet ${target_name}.xcodeproj" >&2
  return 1
}