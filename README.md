# Home Lab Infrastructure & Cybersecurity Environment

Documentation anonymisée de mon environnement de laboratoire personnel conçu pour l'administration Linux, le réseau, la supervision et l'apprentissage pratique en cybersécurité (strictement sur des environnements autorisés comme Hack The Box).

Ce dépôt sert de vitrine technique : il présente l'architecture réelle, les scripts d'automatisation et les retours d'expérience de dépannage, sans exposer de secrets, d'adresses IP réelles ni de clés privées.

## Ce que ce projet démontre
- **Administration & automatisation Linux** : unités et timers `systemd` (`healthcheck`, `maintenance`, `OnFailure`), hooks `pam_exec` et `systemd-sleep`, scripts Bash et fonctions `zsh`.
- **Réseau & accès distant** : filtrage DNS centralisé (`Pi-hole`), accès maillé WireGuard (`Tailscale` en Exit Node et Subnet Router), réservations DHCP et relais Wake-on-LAN.
- **Supervision 100 % sortante** : pipeline d'alertes centralisé vers `ntfy.sh` via un point de publication unique (`/usr/local/bin/notify`) et surveillance SSH (`tcpdump` + filtrage anti-doublon).
- **Hygiène documentaire & sécurité** : anonymisation par placeholders, séparation des rôles entre machines, et journal de dépannage orienté causes racines.

## Statut du projet
- **Actif sur le lab** : Pi-hole (`StevenBlack/hosts`), Tailscale (`Exit Node` / `Subnet Router`), timers `kazi` (`healthcheck` toutes les 1 h, `maintenance` hebdomadaire le dimanche à 04h00), hooks `razer` (`boot`, `idle-sleep`, `system-sleep`, `pam_exec`) et relais Wake-on-LAN.
- **Exemples anonymisés dans le dépôt** : scripts sous `configs/ntfy/`, plan d'adressage DHCP (`configs/router/`) et captures d'écran `ntfy` (`assets/ntfy/`).
- **Évolutions envisagées** : stabilisation de l'identification des hôtes via Tailscale, éventuelle segmentation VLAN si un équipement compatible est ajouté, et meilleure gestion du rate limit `ntfy.sh`.

## Navigation rapide
- [Architecture détaillée](./docs/architecture.md) · [Raspberry Pi `kazi`](./docs/raspberry-pi-kazi.md) · [Endpoints](./docs/endpoints.md)
- [Routeur & plan d'adressage](./docs/router-and-ips.md) · [Dépannage](./docs/troubleshooting.md)
- [Pipeline `ntfy` & scripts](./configs/ntfy/README.md) · [Sources des diagrammes](./diagrams/README.md)

---

## Architecture globale

![Architecture globale du home lab](./assets/diagrams/architecture_homelab.png)

```mermaid
flowchart LR
    Remote["Accès distant Tailscale"] -->|WireGuard| Pi
    HTB["Plateformes de lab HTB"]

    subgraph LAN["Réseau Local - Archer AX23"]
        Router["Routeur DHCP"]
        Pi["Raspberry Pi kazi - Pi-hole, Tailscale, systemd, ntfy"]
        Kali["Kali Linux - Labs et CTF"]
        Mac["MacBook - Dev, notes et SSH"]
        iPhone["iPhone - Mobile et tests"]
        PS5["PlayStation 5 - Jeu"]
    end

    Router --- Pi
    Router --- Kali
    Router --- Mac
    Router --- iPhone
    Router --- PS5

    LAN -.->|DNS| Pi

    Mac -->|SSH et SCP ovpn| Kali
    Mac -->|SSH Admin| Pi
    Kali -->|VPN lab| HTB
    Pi -->|Alertes SSH / hooks| KaziWatch["kazi-ssh-flow-watch"]
    Kali -->|SSH hooks veille & PAM| Pi
    KaziWatch -->|Alertes via env| NTFY["ntfy.sh"]
```

---

## Inventaire des équipements & rôles

| Appareil | Rôle principal | Services / Configuration clé | Adressage (exemple) |
| :--- | :--- | :--- | :--- |
| **TP-Link Archer AX23** | Routeur principal & Wi-Fi 6 | Serveur DHCP avec réservations d'IP fixes (MAC ↔ IP), DNS pointé vers Pi-hole | `192.168.X.1` |
| **Raspberry Pi (`kazi`)** | Serveur d'infrastructure & hub `ntfy` | Pi-hole (DNS), Tailscale (Exit Node & Subnet Router), services `systemd`, `/usr/local/bin/notify`, `kazi-ssh-flow-watch`, `kazi-healthcheck.timer`, `kazi-maintenance.timer`, `ntfy-failure@.service` | `<KAZI_LAN_IP>` / `<KAZI_TAILSCALE_IP>` |
| **Razer Blade (Kali Linux)** | Poste de lab & cybersécurité | Installation bare-metal Kali Linux, SSH par clés (`BatchMode=yes`), `razer-notify-boot.service`, `razer-idle-sleep.timer`, `99-ntfy-razer` (veille/réveil), `razer-ssh-notify` (`pam_exec`) | `192.0.2.X` (ex.) |
| **MacBook** | Poste de travail & prise de notes | Développement, SSH, fonctions `zsh` (`functions/`), gestion `tmux`, notes/captures de lab (`~/Documents/htb`) | `DHCP / Réservé` |
| **iPhone** | Appareil mobile / Tests | Tests d'applications iOS, accès distant via Tailscale | `DHCP` |
| **PlayStation 5** | Console de jeu | Client réseau standard séparé du workflow de lab | `DHCP / Réservé` |

*(Note : toutes les adresses IP et identifiants sont anonymisés ou remplacés par des placeholders. Aucune IP publique ni donnée personnelle réelle n'est exposée dans ce dépôt.)*

---

## Services & Automatisations

### 1. Pipeline de notifications `ntfy` (100 % sortant)
- **Sur `kazi` (Raspberry Pi)** :
  - Point de publication unique via `/usr/local/bin/notify` (aucune commande entrante via `ntfy`).
  - `kazi-ssh-flow-watch.service` : surveille le trafic SSH entrant (port `22`) vers `kazi`, avec exclusion de l'IP connue (`<IGNORED_LAN_IP>`) et anti-doublon.
  - `kazi-boot-notify.service` : alerte au démarrage du Pi.
  - `kazi-healthcheck.timer` (1h) : vérification des seuils disque, CPU, RAM et OOM.
  - `kazi-maintenance.timer` (dim. 04h00) : maintenance et mises à jour hebdomadaires (APT, Tailscale, Pi-hole).
  - `ntfy-failure@.service` : alerte automatique `OnFailure` sur les services critiques (`pihole-FTL`, `tailscaled`).
- **Sur `razer` (Kali Linux)** :
  - Centralise ses alertes vers `kazi` en SSH non-interactif (`BatchMode=yes`, clé `ed25519`).
  - `razer-notify-boot.service` & `razer-idle-sleep.timer` : alertes de démarrage et mise en veille automatique.
  - `razer-ssh-notify` (via `pam/sshd.snippet`) & `99-ntfy-razer` : hooks PAM à l'ouverture de session SSH et hooks veille/reprise.
- *Placeholders utilisés* : `<USER>`, `<KAZI_LAN_IP>`, `<KAZI_TAILSCALE_IP>`, `<IGNORED_LAN_IP>`, `<DEFAULT_TOPIC>`.

### 2. Filtrage DNS (`configs/pihole/`)
- **Pi-hole** : résolution DNS locale et blocage publicitaire/télémétrie pour le réseau.
- **Adlist utilisée** : `https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts` (aucune règle regex ou exception personnalisée).

### 3. Accès distant (`configs/tailscale/`)
- **Tailscale** : réseau maillé WireGuard sans ouverture de ports sur le routeur.
- **`kazi`** agit comme **Exit Node** et **Subnet Router** pour l'accès distant au LAN.
- **Politique ACL** : configuration par défaut de Tailscale (aucune règle personnalisée).

### 4. SSH & Fonctions shell (`functions/`)
- **SSH** : configuration standard (port `22`), authentification par clés `ed25519` pour les scripts automatisés.
- **Fonctions `zsh`** : utilitaires réseau et dev (`razer.zsh`, `rwol.zsh`, `send_ovpn.zsh`, `sleeprazer.zsh`, `tailscale_check.zsh`, `troubleshoot.zsh`, `dev.zsh`, `exitall.zsh`).

---

## Aperçu des notifications `ntfy` (anonymisées)

| Maintenance (`kazi`) | Flux SSH (`kazi`) |
| :---: | :---: |
| ![Kazi Maintenance](./assets/ntfy/kazi_maintenance.png) | ![Kazi Flux SSH](./assets/ntfy/kazi_ssh.png) |

| Connexion SSH (`razer`) | Mise en veille (`razer`) | Reprise (`razer`) |
| :---: | :---: | :---: |
| ![Razer SSH](./assets/ntfy/razer_ssh.png) | ![Razer Veille](./assets/ntfy/razer_suspend.png) | ![Razer En ligne](./assets/ntfy/boot_razer.png) |

---

## Méthodologie de lab & prise de notes

Les laboratoires et exercices (ex. Hack The Box) combinent l'exécution sur la station Kali Linux (`~/htb`) et la centralisation des notes et captures sur le MacBook (`~/Documents/htb`) :

- **Exécution & sorties sur Kali (`~/htb`)** : organisation par dossiers (`machines`, `challenges`, `tools`, `vpn`) avec conservation des résultats d'énumération/reconnaissance (`nmap`, `gobuster`, `whatweb`, etc.).
- **Notes & captures sur MacBook (`~/Documents/htb`)** : fiches structurées par thème (`enumeration`, `gettingStarted`, `tools`, `notes_zsh.txt`) et captures associées (`captures/`).

*(Note : les notes personnelles, captures de lab, sorties brutes, *flags* et fichiers `.ovpn` réels sont exclus du dépôt via `.gitignore`.)*

---

## Structure du dépôt

```text
homelab/
├── README.md                          # Présentation générale et schéma d'architecture
├── LICENSE                            # Licence MIT
├── .gitignore                         # Précaution contre l'ajout accidentel de fichiers locaux
├── .github/
│   └── workflows/
│       └── ci.yml                     # Validation Bash (bash -n) et ShellCheck
├── assets/
│   ├── diagrams/                      # Schéma d'architecture global
│       ├── homelab-architecture.png
│   └── ntfy/                          # Captures d'écran anonymisées des alertes ntfy
│       ├── kazi-maintenance.png
│       ├── kazi-ssh-flow.png
│       ├── razer-boot.png
│       ├── razer-sleep.png
│       └── razer-ssh.png
├── configs/
│   ├── ntfy/
│   │   ├── README.md
│   │   ├── kazi/
│   │   │   ├── scripts/
│   │   │   │   ├── kazi-healthcheck
│   │   │   │   ├── kazi-maintenance
│   │   │   │   ├── kazi-ssh-flow-watch
│   │   │   │   └── notify
│   │   │   └── systemd/
│   │   │       ├── kazi-boot-notify.service
│   │   │       ├── kazi-healthcheck.service
│   │   │       ├── kazi-healthcheck.timer
│   │   │       ├── kazi-maintenance.service
│   │   │       ├── kazi-maintenance.timer
│   │   │       ├── kazi-ssh-flow-watch.service
│   │   │       └── ntfy-failure@.service
│   │   └── razer/
│   │       ├── pam/
│   │       │   └── sshd.snippet
│   │       ├── scripts/
│   │       │   ├── 99-ntfy-razer
│   │       │   ├── razer-idle-sleep
│   │       │   └── razer-ssh-notify
│   │       └── systemd/
│   │           ├── razer-idle-sleep.service
│   │           ├── razer-idle-sleep.timer
│   │           └── razer-notify-boot.service
│   ├── pihole/
│   │   └── README.md                  # Documentation Pi-hole & adlist StevenBlack
│   ├── router/ 
│   │   └── dhcp-ip-plan-exemple.md    # Plan d'adressage anonymisé
│   └── tailscale/
│       └── README.md                  # Documentation Exit Node & Subnet Router
├── diagrams/                          # Diagrammes sources
│   ├── homelab-topology.mmd
│   ├── ntfy-pipeline.mmd
│   └── README.md   
├── docs/
│   ├── architecture.md                # Détails réseau, DNS et segmentation logique
│   ├── endpoints.md                   # Rôles du MacBook, iPhone, PS5 et Kali
│   ├── raspberry-pi-kazi.md           # Configuration Pi-hole, Tailscale, systemd et ntfy
│   ├── router-and-ips.md              # Stratégie DHCP et réservations d'IP
│   └── troubleshooting.md             # Journal des incidents résolus (dont HTTP/2 429 ntfy.sh)
└── functions/
    ├── dev/
    │   └── dev.zsh
    ├── network/
    │   ├── razer.zsh
    │   ├── rwol.zsh
    │   ├── send_ovpn.zsh
    │   ├── sleeprazer.zsh
    │   ├── tailscale_check.zsh
    │   └── troubleshoot.zsh
    └── shell/
        └── exitall.zsh
```

---

## Bonnes pratiques de sécurité appliquées

- **Aucun secret en clair** : utilisation de variables d'environnement, de placeholders (`<USER>`, `<KAZI_LAN_IP>`, `<KAZI_TAILSCALE_IP>`, `<IGNORED_LAN_IP>`, `<DEFAULT_TOPIC>`) et de captures d'écran anonymisées.
- **Authentification SSH** : clés `ed25519` dédiées pour les automatisations (`BatchMode=yes`).
- **Exposition minimale** : accès distant géré via Tailscale (aucune redirection de port vers SSH sur le routeur).
- **Cloisonnement d'usage** : la station Kali est strictement dédiée aux laboratoires autorisés et aux exercices éducatifs.

---

## Cadre légal et éthique

Tous les outils, scripts et configurations liés à la cybersécurité dans ce dépôt sont utilisés exclusivement à des fins d'apprentissage personnel et sur des environnements de laboratoire autorisés (ex. Hack The Box).