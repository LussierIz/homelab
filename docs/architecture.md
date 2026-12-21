# Architecture réseau et système du Home Lab

Ce document décrit l'architecture logique du réseau local, la circulation des flux entre les équipements, le pipeline de notifications `ntfy`, le workflow d'automatisation et les choix techniques retenus pour administrer le home lab.

![Architecture globale du home lab](../assets/diagrams/architecture_homelab.png)

---

## 1. Vue d'ensemble logique

L'infrastructure repose sur une séparation logique des rôles :

- **Couche réseau (TP-Link Archer AX23)** : assure le routage vers Internet, la couverture Wi-Fi 6 et l'attribution des adresses IP locales (DHCP) avec des réservations statiques pour les équipements clés.
- **Couche infrastructure (Raspberry Pi — `kazi`)** : centralise la résolution DNS (Pi-hole avec la liste `StevenBlack/hosts`), l'accès distant sécurisé (Tailscale en Subnet Router / Exit Node), l'exécution des services (`systemd`), le hub de notifications (`ntfy.sh` via `/usr/local/bin/notify`), la surveillance SSH (`kazi-ssh-flow-watch.service`), les vérifications périodiques (`kazi-healthcheck.timer`, `kazi-maintenance.timer`), la gestion d'échecs (`ntfy-failure@.service`) et le relais Wake-on-LAN (WoL).
- **Couche travail et prise de notes (MacBook)** : poste principal utilisé pour le développement, la gestion en ligne de commande (SSH, `tmux`, fonctions `zsh` dans `functions/`), la préparation/audit du dépôt `homelab`, la structuration des notes/captures (`~/Documents/htb`) et le transfert des fichiers de configuration VPN de lab vers la station Kali.
- **Couche laboratoire (Razer Blade — Kali Linux)** : machine dédiée en bare-metal reliée en **LAN (Ethernet)** pour les laboratoires de cybersécurité et les CTF autorisés (ex. Hack The Box), réveillée à la demande via WoL, et dotée d'unités/hooks `ntfy` (`razer-notify-boot.service`, `razer-idle-sleep.timer`, `99-ntfy-razer` et `razer-ssh-notify`).
- **Couche clients (iPhone, PS5)** : équipements standards du réseau local (réception des notifications, tests mobiles, usage quotidien et jeu).

---

## 2. Schéma des flux réseau

```mermaid
flowchart TB
    Internet["Internet / WAN"]
    HTB["Plateformes de lab HTB"]
    Remote["Appareils distants Tailscale"]

    subgraph LAN["Réseau Local - Archer AX23"]
        Router["Routeur et DHCP"]
        Pi["Raspberry Pi kazi - Pi-hole, Tailscale, systemd, ntfy hub, WoL"]
        Kali["Station Kali Linux - LAN Ethernet + hooks ntfy"]
        Mac["MacBook"]
        iPhone["iPhone"]
        PS5["PlayStation 5"]
    end

    Router --- Internet
    Remote -->|WireGuard Tailscale| Pi
    Router --- Pi
    Router --- Kali
    Router --- Mac
    Router --- iPhone
    Router --- PS5

    LAN -.->|Requêtes DNS| Pi
    Mac -->|SSH, SCP ovpn et WoL| Kali
    Mac -->|SSH Admin| Pi
    Kali -->|VPN de lab ovpn| HTB
    Kali -->|SSH BatchMode veille, boot & PAM| Pi
    Pi -->|tcpdump port 22 + filtrage| Pi
    Pi -->|Alertes via notify| NTFY["ntfy.sh"]
```

---

## 3. Détail des flux principaux

| Source | Destination | Protocole / Outil | Rôle du flux |
| :--- | :--- | :--- | :--- |
| **Appareils du LAN** | **Raspberry Pi (`kazi`)** | DNS (port 53) | Filtrage et résolution DNS centralisée via Pi-hole (`StevenBlack/hosts`). |
| **Appareils distants** | **Raspberry Pi (`kazi`)** | WireGuard (Tailscale) | Accès sécurisé au LAN (Subnet Router) ou routage de sortie (Exit Node), sans ouvrir de ports sur le routeur. |
| **MacBook** | **Raspberry Pi (`kazi`)** | SSH | Administration des services, scripts `configs/ntfy/kazi/scripts/`, supervision et relais Wake-on-LAN. |
| **MacBook** | **Station Kali** | SSH / SCP | Administration à distance, mise en veille à la demande et transfert sécurisé des fichiers `.ovpn` de laboratoire. |
| **Station Kali** | **Raspberry Pi (`kazi`)** | SSH (`BatchMode=yes`, `pam_exec`, `systemd-sleep`, `systemd`) | Transmission des événements de démarrage (`razer-notify-boot.service`), veille/réveil (`99-ntfy-razer`, `razer-idle-sleep.timer`) et session SSH (`razer-ssh-notify`) vers le hub `ntfy`. |
| **Station Kali** | **Hack The Box** | OpenVPN (`.ovpn`) | Connexion isolée aux environnements de laboratoire autorisés. |
| **Raspberry Pi (`kazi`)** | **`ntfy.sh`** | HTTPS (via `/usr/local/bin/notify`) | Publication 100 % sortante des alertes (placeholders `<DEFAULT_TOPIC>` / `<KAZI_LAN_IP>` / `<KAZI_TAILSCALE_IP>` dans le dépôt ; limites `HTTP/2 429` en cas de tests répétés). |

---

## 4. Choix d'architecture, sécurité et limites

- **Aucun port ouvert sur Internet (Zero Port Forwarding)** : l'accès distant passe exclusivement par le réseau maillé chiffré Tailscale, ce qui réduit fortement la surface d'exposition du routeur.
- **Pipeline `ntfy` 100 % sortant et centralisé** : `/usr/local/bin/notify` sur `kazi` est l'unique point de publication (aucune commande entrante via `ntfy`). Le topic `ntfy` n'est pas considéré comme une authentification suffisante à lui seul ; aucune donnée sensible, clé ou mot de passe n'est transmis.
- **Précaution sur les fichiers sensibles** : `.gitignore` est utilisé comme une précaution contre l'ajout accidentel de fichiers locaux (`.env`, `.ovpn`, `.bak`, `.log`, `.stamp`), complétée par des vérifications avant commit.
- **Séparation logique des rôles et économie d'énergie** : Kali Linux tourne en bare-metal sur une machine dédiée, séparée du poste de travail quotidien et des clients personnels, et peut être réveillée ou mise en veille à distance selon les besoins.
- **Limites et récupération** :
  - Pas de segmentation VLAN sur le routeur actuel et ACL Tailscale conservées par défaut.
  - Si `kazi` est indisponible, la résolution DNS LAN, le relais WoL et les notifications centralisées sont interrompus (récupération via accès direct au routeur/console locale et redémarrage des services `systemd`).
  - Les rafales de tests peuvent déclencher un `HTTP/2 429` côté `ntfy.sh` ; l'usage de fichiers `.stamp` limite les doublons.

---

## 5. Évolutions envisagées

- Stabiliser l'identification des hôtes face aux rotations d'IP DHCP du MacBook (réservation DHCP cohérente avec l'adresse Wi-Fi privée macOS et/ou corrélation Tailscale dans `kazi-ssh-flow-watch`).
- Ajouter une segmentation réseau plus stricte (VLAN ou réseau invité) si un équipement compatible est intégré à l'avenir.
- Enrichir la supervision des services sur `kazi` (tableaux de bord, gestion du cooldown face au rate limit `ntfy.sh` ou alertes automatisées supplémentaires).
- Documenter davantage les scripts d'automatisation et de sauvegarde des configurations dans `docs/` et `configs/`.