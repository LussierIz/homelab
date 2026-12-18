# Plan d'adressage DHCP & Réservations IP (Exemple anonymisé)

Modèle de référence pour documenter les réservations MAC ↔ IP sur le **TP-Link Archer AX23** sans exposer d'adresses IP réelles, d'adresses MAC réelles ni de secrets.

> Note : les scripts/fonctions du dépôt (ex. `tscheck`) peuvent être surchargés via variables d'environnement (`PIHOLE_LAN`, `RAZER_LAN`, `KAZI_TS`) afin de garder les valeurs réelles hors Git.

---

## Paramètres DHCP généraux

| Paramètre | Exemple | Notes |
| :--- | :--- | :--- |
| **Sous-réseau LAN** | `192.168.X.0/24` | Remplacer `X` en local (hors dépôt) |
| **Passerelle** | `192.168.X.1` | TP-Link Archer AX23 (Zero Port Forwarding) |
| **DNS primaire** | `192.168.X.10` | Pi-hole sur `kazi` (via DHCP ou client) |

---

## Réservations MAC ↔ IP (modèle)

| Hôte | Connexion | IP (exemple) | MAC (exemple) | Rôle |
| :--- | :--- | :--- | :--- | :--- |
| **TP-Link Archer AX23** | LAN / Wi-Fi | `192.168.X.1` | `02:XX:XX:XX:XX:01` | Passerelle et serveur DHCP |
| **Raspberry Pi (`kazi`)** | Wi-Fi | `192.168.X.10` | `02:XX:XX:XX:XX:10` | Pi-hole, Tailscale, relais WoL, hub `ntfy` |
| **Razer Blade (Kali)** | Ethernet | `192.168.X.20` | `02:XX:XX:XX:XX:20` | Cible WoL (MAC NIC filaire requise), SSH/SCP (`.ovpn`), hooks `ntfy` |
| **MacBook** | Wi-Fi / LAN | `192.168.X.30` | `02:XX:XX:XX:XX:30` | Poste admin (`tscheck`, `tmux`) — désactiver/surveiller la MAC privée |
| **iPhone** | Wi-Fi | `DHCP` | `02:XX:XX:XX:XX:40` | Tailscale, tests Xcode, notifications `ntfy.sh` |
| **PlayStation 5** | LAN / Wi-Fi | `DHCP / Réservé` | `02:XX:XX:XX:XX:50` | Client standard isolé |