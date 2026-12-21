# Plan d'adressage DHCP & Réservations IP (Exemple anonymisé)

Modèle de référence pour documenter les réservations MAC ↔ IP sur le **TP-Link Archer AX23** sans exposer d'adresses IP réelles, d'adresses MAC réelles ni de secrets.

> Note : les scripts et fonctions du dépôt (ex. `tscheck` / `tailscale_check.zsh`, `rwol.zsh`, `send_ovpn.zsh`, `sleeprazer.zsh`) peuvent être surchargés via variables d'environnement (`PIHOLE_LAN`, `RAZER_LAN`, `KAZI_TS`) afin de garder les valeurs réelles hors Git.

---

## Paramètres DHCP généraux

| Paramètre | Exemple / Placeholder | Notes |
| :--- | :--- | :--- |
| **Sous-réseau LAN** | `<LAN_SUBNET>` (`192.168.X.0/24`) | Remplacer en local (hors dépôt) |
| **Passerelle** | `192.168.X.1` | TP-Link Archer AX23 (Zero Port Forwarding) |
| **DNS primaire** | `<KAZI_LAN_IP>` (`192.168.X.10`) | Pi-hole sur `kazi` (`StevenBlack/hosts`, via DHCP ou client) |

---

## Réservations MAC ↔ IP (modèle)

| Hôte | Connexion | IP (exemple) | MAC (exemple) | Rôle |
| :--- | :--- | :--- | :--- | :--- |
| **TP-Link Archer AX23** | LAN / Wi-Fi | `192.168.X.1` | `02:XX:XX:XX:XX:01` | Passerelle et serveur DHCP |
| **Raspberry Pi (`kazi`)** | Wi-Fi | `<KAZI_LAN_IP>` | `02:XX:XX:XX:XX:10` | Pi-hole, Tailscale (Exit Node / Subnet Router), relais WoL, hub `ntfy` |
| **Razer Blade (Kali)** | Ethernet | `192.0.2.X` | `02:XX:XX:XX:XX:20` | Cible WoL (MAC NIC filaire requise), SSH/SCP (`.ovpn`), hooks `ntfy` (`99-ntfy-razer`, `razer-ssh-notify`, `razer-notify-boot.service`, `razer-idle-sleep.timer`) |
| **MacBook** | Wi-Fi / LAN | `<IGNORED_LAN_IP>` | `02:XX:XX:XX:XX:30` | Poste admin (`tmux`, `functions/`) — surveiller/stabiliser la MAC privée |
| **iPhone** | Wi-Fi | `DHCP` | `02:XX:XX:XX:XX:40` | Tailscale, tests Xcode, notifications `ntfy.sh` |
| **PlayStation 5** | LAN / Wi-Fi | `DHCP / Réservé` | `02:XX:XX:XX:XX:50` | Client standard isolé |