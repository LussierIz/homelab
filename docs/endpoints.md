# Équipements terminaux (Endpoints)

Ce document décrit le rôle, la configuration réseau et l'usage quotidien des différents appareils connectés au home lab.

---

## 1. MacBook (Poste d'administration & prise de notes)

- **Rôle** : station de travail principale pour le développement, l'administration SSH, la préparation/audit des dépôts (`homelab`) et la gestion de la documentation.
- **Outils principaux** : `iTerm2`, `zsh`, `tmux`, `SSH` / `SCP`, `Xcode`, éditeurs terminal (`vim`/`nano`) et VS Code.
- **Automatisation locale (`~/.zshrc` & `functions/`)** :
  - Diagnostic rapide de Tailscale, de la joignabilité de `kazi` et de la résolution DNS Pi-hole (`tailscale_check.zsh`, `troubleshoot.zsh`).
  - Réveil à distance (`Wake-on-LAN` via `rwol.zsh`), gestion de la session Kali (`razer.zsh`) et mise en veille SSH (`sleeprazer.zsh`).
  - Transfert sécurisé des fichiers `.ovpn` vers Kali via `scp` (`send_ovpn.zsh`).
- **Prise de notes** : centralisation des fiches de révision, modules et captures d'écran dans `~/Documents/htb` (`notes/modules/`, `notes/tools/`, `captures/`).
- **Point d'attention réseau** : rotations d'IP LAN possibles (à surveiller avec la réservation DHCP et l'adresse Wi-Fi privée macOS), ce qui peut affecter les règles/exclusions basées sur l'IP source (`<IGNORED_LAN_IP>`).

---

## 2. Razer Blade — Kali Linux (Station de lab & cybersécurité)

- **Installation** : Kali Linux en **bare-metal** (machine dédiée, séparée de l'environnement quotidien).
- **Connectivité** : reliée en **LAN (Ethernet)** pour garantir une latence stable et le bon fonctionnement du Wake-on-LAN.
- **Sécurité d'accès** :
  - Authentification SSH par clés `ed25519` (et relais automatisé en `BatchMode=yes` vers `kazi`).
  - Accès SSH prévu pour le LAN / réseau Tailscale (à restreindre aux IP sources autorisées si nécessaire).
  - Connexion aux laboratoires autorisés (ex. Hack The Box) via des fichiers OpenVPN (`.ovpn`) isolés dans `~/htb/vpn`.
- **Hooks & pipeline `ntfy` (versionnés dans `configs/ntfy/razer/`)** :
  - `systemd/razer-notify-boot.service` : notification au démarrage du poste.
  - `systemd/razer-idle-sleep.timer` & `razer-idle-sleep.service` (`scripts/razer-idle-sleep`) : mise en veille planifiée / automatisée.
  - `scripts/99-ntfy-razer` : notifications `pre`/`post` de veille (`suspend`) vers `kazi` avec anti-rebond (`.stamp` / cooldown).
  - `scripts/razer-ssh-notify` + `pam/sshd.snippet` : hook `pam_exec` sur ouverture de session SSH vers `kazi`.
  - Limite connue : `journalctl` sans `sudo` peut paraître vide pour les hooks exécutés en `root`, et les tests répétés peuvent déclencher un `HTTP/2 429` sur `ntfy.sh`.
- **Organisation de travail (`~/htb`)** : structurée en `machines/`, `challenges/`, `tools/` et `vpn/` pour conserver les sorties d'énumération (`nmap`, `gobuster`, `whatweb`, etc.) par cible.

---

## 3. iPhone (Client mobile & tests)

- **Rôle** : appareil mobile quotidien, réception des notifications `ntfy.sh` (relayées via `kazi`) et tests d'applications iOS développées avec Xcode.
- **Accès distant** : intégré au réseau Tailscale pour accéder au home lab en déplacement si nécessaire.

---

## 4. PlayStation 5 (Console de jeu)

- **Rôle** : équipement personnel dédié au jeu, totalement indépendant du workflow de laboratoire et d'administration.
- **Réseau** : client standard du LAN bénéficiant du filtrage DNS centralisé via Pi-hole (`StevenBlack/hosts`).