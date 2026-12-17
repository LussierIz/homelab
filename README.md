# Home Lab Infrastructure & Cybersecurity Environment

Documentation complète de mon environnement de laboratoire personnel conçu pour l'administration système, le réseau, l'automatisation et l'apprentissage pratique en cybersécurité (strictement dans un cadre éducatif sur des plateformes autorisées comme Hack The Box).

## Objectifs du projet

- Centraliser le filtrage DNS et l'accès distant sécurisé au réseau local.
- Automatiser les tâches d'administration et les alertes d'état des services.
- Isoler et structurer une station dédiée aux laboratoires de cybersécurité et aux CTF.
- Maintenir une documentation claire, reproductible et exempte de secrets.

---

## Architecture globale

```mermaid
flowchart LR
    Remote["Accès distant Tailscale"] -->|WireGuard| Pi
    HTB["Plateformes de lab HTB"]

    subgraph LAN["Réseau Local - Archer AX23"]
        Router["Routeur DHCP"]
        Pi["Raspberry Pi kazi - Pi-hole, Tailscale, systemd, ntfy"]
        Kali["Kali Linux - Labs et CTF"]
        Mac["MacBook - Dev et SSH"]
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
    Pi -->|Alertes via env| NTFY["ntfy.sh"]
```
---

## Inventaire des équipements & rôles

| Appareil | Rôle principal | Services / Configuration clé | Adressage (exemple) |
| :--- | :--- | :--- | :--- |
| **TP-Link Archer AX23** | Routeur principal & Wi-Fi 6 | Serveur DHCP avec réservations d'IP fixes (MAC ↔ IP), DNS pointé vers Pi-hole | `192.168.X.1` |
| **Raspberry Pi (`kazi`)** | Serveur d'infrastructure | Pi-hole (DNS), Tailscale (Subnet Router / Exit Node à la demande), services `systemd`, alertes `ntfy.sh` | `192.168.X.10` (ex.) |
| **Razer Blade (Kali Linux)** | Poste de lab & cybersécurité | Installation bare-metal Kali Linux, accès SSH par clés protégées par passphrase | `192.168.X.20` (ex.) |
| **MacBook** | Poste de travail principal | Développement, SSH, gestion `tmux`, transfert des fichiers `.ovpn` vers Kali | `DHCP / Réservé` |
| **iPhone** | Appareil mobile / Tests | Tests d'applications iOS, accès distant via Tailscale | `DHCP / Réservé` |
| **PlayStation 5** | Console de jeu | Client réseau standard séparé du workflow de lab | `DHCP / Réservé` |

*(Note : les adresses IP ci-dessus sont des exemples anonymisés. Aucune IP publique ni donnée d'identification réelle n'est exposée dans ce dépôt.)*

---

## Services & Automatisations

### 1. Infrastructure sur le Raspberry Pi (`kazi`)
- **Filtrage DNS (Pi-hole)** : centralise la résolution DNS du réseau local et réduit le trafic publicitaire/tracking.
- **Accès distant (Tailscale)** : réseau maillé basé sur WireGuard permettant l'accès sécurisé au LAN sans ouvrir de ports directement sur Internet.
- **Supervision & Alertes (`systemd` + `ntfy.sh`)** : exécution de services/scripts de vérification envoyant des notifications en temps réel via `ntfy.sh`.
  - *Sécurité* : l'URL et le topic `ntfy.sh` ne sont jamais versionnés ; ils sont injectés via un fichier d'environnement local (`EnvironmentFile`) hors du dépôt.

### 2. Workflow de transfert VPN de lab (MacBook → Kali)
Pour simplifier le lancement des laboratoires Hack The Box, un script Bash automatise le transfert sécurisé (`scp` via clés SSH) du fichier de configuration `.ovpn` depuis le poste principal vers la station Kali.

- **Version anonymisée** : voir [`configs/kali/vpn-transfer-example.sh`](configs/kali/vpn-transfer-example.sh).
- **Sécurité** : les fichiers `.ovpn` réels, identifiants et adresses IP privées sont exclus via `.gitignore`.

---

## Structure du dépôt

```text
homelab/
├── README.md                          # Présentation générale et schéma d'architecture
├── .gitignore                         # Exclusion des secrets, clés SSH, .env et .ovpn
├── docs/
│   ├── architecture.md                # Détails réseau, DNS et segmentation logique
│   ├── router-and-ips.md              # Stratégie DHCP et réservations d'IP
│   ├── raspberry-pi-kazi.md           # Configuration Pi-hole, Tailscale, systemd et ntfy
│   ├── endpoints.md                   # Rôles du MacBook, iPhone, PS5 et Kali
│   └── troubleshooting.md             # Journal des incidents résolus
├── configs/
│   ├── router/
│   │   └── dhcp-ip-plan.example.md    # Plan d'adressage anonymisé
│   ├── raspberry-pi/
│   │   ├── systemd/
│   │   │   └── alert-example.service  # Exemple d'unité systemd
│   │   ├── scripts/
│   │   │   └── notify-example.sh      # Script utilisant NTFY_URL en variable d'env
│   │   └── env/
│   │       └── alert.example.env      # Modèle .env sans secret
│   └── kali/
│       ├── ssh-hardening.example.conf # Exemple de configuration SSH sécurisée
│       └── vpn-transfer-example.sh    # Script anonymisé de transfert .ovpn
└── assets/
    └── homelab-diagram.png            # (Optionnel) Diagramme exporté (Excalidraw / Draw.io)
```

---

## Bonnes pratiques de sécurité appliquées

- **Aucun secret en clair** : utilisation de variables d'environnement et de fichiers `.example` dans le dépôt.
- **Accès SSH durci** : authentification par clés SSH protégées par passphrase et réservations d'IP locales.
- **Exposition minimale** : accès distant géré via Tailscale (pas de port forwarding direct vers SSH sur le routeur).
- **Cloisonnement d'usage** : la station Kali est strictement dédiée aux laboratoires autorisés et aux exercices éducatifs.

---

## Cadre légal et éthique

Tous les outils, scripts et configurations liés à la cybersécurité dans ce dépôt sont utilisés exclusivement à des fins d'apprentissage personnel et sur des environnements de laboratoire autorisés (ex. Hack The Box).