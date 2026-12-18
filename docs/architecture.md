# Architecture réseau et système du Home Lab

Ce document décrit l'architecture logique du réseau local, la circulation des flux entre les équipements, le pipeline de notifications `ntfy`, le workflow d'automatisation et les choix techniques retenus pour sécuriser et administrer le home lab.

---

## 1. Vue d'ensemble logique

L'infrastructure repose sur une séparation claire des rôles :

- **Couche réseau (TP-Link Archer AX23)** : assure le routage vers Internet, la couverture Wi-Fi 6 et l'attribution des adresses IP locales (DHCP) avec des réservations statiques pour les équipements clés.
- **Couche infrastructure (Raspberry Pi — `kazi`)** : centralise la résolution DNS (Pi-hole), l'accès distant sécurisé (Tailscale en Subnet Router / Exit Node à la demande), l'exécution des services (`systemd`), le hub de notifications (`ntfy.sh` via `/usr/local/bin/notify`), la surveillance SSH (`kazi-ssh-flow-watch.service`) et le relais Wake-on-LAN (WoL).
- **Couche travail et prise de notes (MacBook)** : poste principal utilisé pour le développement, la gestion en ligne de commande (SSH, `tmux`, fonctions `zsh` dont `tcheck`), la préparation/audit du dépôt `homelab`, la structuration des notes/captures (`~/Documents/htb`) et le transfert des fichiers de configuration VPN de lab vers la station Kali.
- **Couche laboratoire (Razer Blade — Kali Linux)** : machine dédiée en bare-metal reliée en **LAN (Ethernet)** aux laboratoires de cybersécurité et aux CTF autorisés (ex. Hack The Box), réveillée à la demande via WoL, accessible en SSH uniquement depuis l'IP du MacBook et dotée de hooks `ntfy` (`99-ntfy-razer` et `razer-ssh-notify`).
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
    Mac -->|SSH IP autorisée, SCP ovpn et WoL| Kali
    Mac -->|SSH Admin| Pi
    Kali -->|VPN de lab ovpn| HTB
    Kali -->|SSH hooks veille & PAM| Pi
    Pi -->|tcpdump port 22 + filtrage| Pi
    Pi -->|Alertes via env / notify| NTFY["ntfy.sh"]
```

---

## 3. Détail des flux principaux

| Source | Destination | Protocole / Outil | Rôle du flux |
| :--- | :--- | :--- | :--- |
| **Appareils du LAN** | **Raspberry Pi (`kazi`)** | DNS (port 53) | Filtrage et résolution DNS centralisée via Pi-hole. |
| **Appareils distants** | **Raspberry Pi (`kazi`)** | WireGuard (Tailscale) | Accès sécurisé au LAN (Subnet Router) ou routage de sortie à la demande (Exit Node), sans ouvrir de ports sur le routeur. |
| **MacBook** | **Raspberry Pi (`kazi`)** | SSH | Administration des services, scripts `configs/ntfy/kazi/`, supervision et relais Wake-on-LAN. |
| **MacBook** | **Station Kali** | SSH / SCP | Administration à distance (IP source autorisée uniquement), mise en veille à la demande et transfert sécurisé des fichiers `.ovpn` de laboratoire. |
| **Station Kali** | **Raspberry Pi (`kazi`)** | SSH (`pam_exec` / `systemd-sleep`) | Transmission des événements de veille/réveil (`99-ntfy-razer`) et d'ouverture de session SSH (`razer-ssh-notify`) vers le hub `ntfy`. |
| **Station Kali** | **Hack The Box** | OpenVPN (`.ovpn`) | Connexion isolée aux environnements de laboratoire autorisés. |
| **Raspberry Pi (`kazi`)** | **`ntfy.sh`** | HTTPS (`curl` via `/usr/local/bin/notify`) | Publication centralisée des alertes (topic/URL sanitisés en placeholders dans le dépôt ; limites `HTTP/2 429` en cas de tests répétés). |

---

## 4. Choix d'architecture et sécurité

- **Aucun port ouvert sur Internet (Zero Port Forwarding)** : l'accès distant passe exclusivement par le réseau maillé chiffré Tailscale, ce qui réduit fortement la surface d'exposition du routeur.
- **Connexion LAN et restriction d'accès SSH** : la station Kali est reliée en LAN (Ethernet) pour assurer une liaison stable et le support fiable du Wake-on-LAN. L'accès SSH est restreint à l'adresse IP du MacBook en complément de l'authentification par clé SSH protégée par passphrase.
- **Pipeline `ntfy` centralisé et sanitisé** : les scripts de `configs/ntfy/` (sans extension avec `#!/usr/bin/env bash`, validés avec `bash -n`) utilisent des placeholders (`<NTFY_TOPIC>`, IP LAN/Tailscale) afin qu'aucun secret ou identifiant ne soit exposé côté client ni dans Git.
- **Séparation des secrets et de la configuration** : les variables sensibles (comme le topic `ntfy.sh`), clés SSH, fichiers `.ovpn`, sauvegardes (`.bak`), journaux (`.log`), fichiers de cooldown (`.stamp`) et sorties brutes de lab sont exclus du dépôt via `.gitignore` ou injectés localement.
- **Cloisonnement et économie d'énergie** : Kali Linux tourne en bare-metal sur une machine dédiée, séparée du poste de travail quotidien et des clients personnels, et peut être réveillée ou mise en veille à distance selon les besoins.

---

## 5. Évolutions envisagées

- Stabiliser l'identification des hôtes face aux rotations d'IP DHCP du MacBook (réservation DHCP cohérente avec l'adresse Wi-Fi privée macOS et/ou corrélation Tailscale dans `kazi-ssh-flow-watch`).
- Ajouter une segmentation réseau plus stricte (VLAN ou réseau invité) si un équipement compatible est intégré à l'avenir.
- Enrichir la supervision des services sur `kazi` (tableaux de bord, gestion du cooldown face au rate limit `ntfy.sh` ou alertes automatisées supplémentaires).
- Documenter davantage les scripts d'automatisation et de sauvegarde des configurations dans `docs/` et `configs/`.