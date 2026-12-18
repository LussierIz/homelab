```markdown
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
| **Raspberry Pi (`kazi`)** | Serveur d'infrastructure & hub `ntfy` | Pi-hole (DNS), Tailscale (Subnet Router / Exit Node à la demande), services `systemd`, `notify`, `kazi-ssh-flow-watch.service` (`tcpdump` port 22 + filtrage IP), relais Wake-on-LAN (Wi-Fi) | `192.168.X.10` (ex.) |
| **Razer Blade (Kali Linux)** | Poste de lab & cybersécurité | Installation bare-metal Kali Linux, accès SSH par clés protégées par passphrase, hooks `99-ntfy-razer` (veille/réveil) et `razer-ssh-notify` (`pam_exec`) | `192.168.X.20` (ex.) |
| **MacBook** | Poste de travail & prise de notes | Développement, SSH, gestion `tmux`, notes/captures de lab (`~/Documents/htb`), transfert des fichiers `.ovpn` vers Kali | `DHCP / Réservé` |
| **iPhone** | Appareil mobile / Tests | Tests d'applications iOS, accès distant via Tailscale | `DHCP` |
| **PlayStation 5** | Console de jeu | Client réseau standard séparé du workflow de lab | `DHCP / Réservé` |

*(Note : les adresses IP ci-dessus sont des exemples anonymisés. Aucune IP publique ni donnée d'identification réelle n'est exposée dans ce dépôt.)*

---

## Services & Automatisations

### 1. Infrastructure & pipeline de notifications sur le Raspberry Pi (`kazi`)
- **Filtrage DNS (Pi-hole)** : centralise la résolution DNS du réseau local et réduit le trafic publicitaire/tracking.
- **Accès distant (Tailscale)** : réseau maillé basé sur WireGuard permettant l'accès sécurisé au LAN sans ouvrir de ports directement sur Internet.
- **Supervision & Alertes (`systemd` + `ntfy.sh`)** :
  - Point de publication unique via `/usr/local/bin/notify` (sanitisé avec `<NTFY_TOPIC>` dans le dépôt) pour éviter d'exposer le topic ou les identifiants sur les clients.
  - Surveillance des flux SSH entrants (`kazi-ssh-flow-watch.service` / `kazi-ssh-flow-watch`) basée sur `tcpdump` (port `22`), avec exclusion des IP locales/connues (placeholders `<MAC_LAN_IP>`, `<RAZER_LAN_IP>`, `<KAZI_LAN_IP>`, `<KAZI_TS_IP>`) et cooldown.
  - *Sécurité* : l'URL et le topic `ntfy.sh` ne sont jamais versionnés ; ils sont injectés via un fichier d'environnement local (`EnvironmentFile`) hors du dépôt.

### 2. Hooks système & alertes sur la station Razer (Kali)
- **Veille / réveil (`99-ntfy-razer`)** : hook `systemd-sleep` (`pre`/`post` sur `suspend`) avec anti-rebond (`stamp` / cooldown) qui notifie `kazi` via SSH (`/etc/ssh/ntfy/id_ed25519`).
- **Connexions SSH (`razer-ssh-notify` + `sshd.snippet`)** : hook `pam_exec` sur `open_session` avec cooldown qui transmet les événements de session vers `kazi`.

### 3. Workflow de transfert VPN de lab (MacBook → Kali)
Pour simplifier le lancement des laboratoires Hack The Box, un script Bash automatise le transfert sécurisé (`scp` via clés SSH) du fichier de configuration `.ovpn` depuis le poste principal vers la station Kali.

- **Version anonymisée** : voir [`configs/kali/vpn-transfer-example.sh`](configs/kali/vpn-transfer-example.sh).
- **Sécurité** : les fichiers `.ovpn` réels, identifiants et adresses IP privées sont exclus via `.gitignore`.

### 4. Gestion d'alimentation à distance (Wake-on-LAN)
La station Kali n'a pas besoin de rester allumée en permanence : elle peut être réveillée à la demande depuis le MacBook grâce au **Wake-on-LAN (WoL)** relayé par le Raspberry Pi (`kazi`) via Tailscale, puis remise en veille à distance une fois la session de lab terminée.

---

## Méthodologie de lab & prise de notes

Les laboratoires et exercices (ex. Hack The Box) combinent l'exécution sur la station Kali Linux (`~/htb`) et la centralisation des notes et captures sur le MacBook (`~/Documents/htb`) :

- **Exécution & sorties sur Kali (`~/htb`)** : organisation par dossiers (`machines`, `challenges`, `tools`, `vpn`) avec conservation des résultats d'énumération/reconnaissance (`nmap`, `gobuster`, `whatweb`, etc.) par cible ou lab.
- **Notes & captures sur MacBook (`~/Documents/htb`)** : structuration des fiches de révision et notes de lab par thème (`enumeration`, `gettingStarted`, `tools` comme `nmap`, `dig`, `host`, `dnsx`, `curl`/`jq`, `Netcat`, `shodan`, `Tmux`, ainsi que `notes_zsh.txt`) et des captures d'écran associées (`captures/`).

```text
 ~/Documents/htb
├── captures/
│   ├── enumeration_map.png
│   └── enumeration.png
└── notes/
    ├── modules/
    │   ├── enumeration/
    │   │   ├── notes_domain_information.txt
    │   │   └── notes_footprint.txt
    │   └── gettingStarted/
    │       └── notes_premier_lab_01.txt
    ├── notes_zsh.txt
    └── tools/
        ├── notes_curl_et_jq.txt
        ├── notes_dig.txt
        ├── notes_dnsx.txt
        ├── notes_host.txt
        ├── notes_Netcat.txt
        ├── notes_nmap.txt
        ├── notes_shodan.txt
        └── notes_Tmux.txt
```

*(Note : les notes personnelles, captures de lab, sorties brutes, *flags* et fichiers `.ovpn` réels sont exclus du dépôt via `.gitignore`.)*

---

## Structure du dépôt

```text
homelab/
├── README.md                          # Présentation générale et schéma d'architecture
├── .gitignore                         # Exclusion des secrets, clés SSH, .env, .ovpn, .bak, .log, .stamp
├── docs/
│   ├── architecture.md                # Détails réseau, DNS et segmentation logique
│   ├── router-and-ips.md              # Stratégie DHCP et réservations d'IP
│   ├── raspberry-pi-kazi.md           # Configuration Pi-hole, Tailscale, systemd et ntfy
│   ├── endpoints.md                   # Rôles du MacBook, iPhone, PS5 et Kali
│   └── troubleshooting.md             # Journal des incidents résolus (dont HTTP/2 429 ntfy.sh)
├── configs/
│   ├── ntfy/
│   │   ├── kazi/
│   │   │   ├── etc/systemd/system/kazi-ssh-flow-watch.service
│   │   │   └── usr/local/bin/
│   │   │       ├── kazi-ssh-flow-watch
│   │   │       └── notify
│   │   └── razer/
│   │       ├── etc/pam.d/sshd.snippet
│   │       ├── lib/systemd/system-sleep/99-ntfy-razer
│   │       └── usr/local/bin/razer-ssh-notify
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
├── diagrams/                          # Diagrammes sources
└── assets/
    └── homelab-diagram.png            # (Optionnel) Diagramme exporté (Excalidraw / Draw.io)
```

---

## Journal récent (validations & limites connues)

- **Pipeline `ntfy` intégré et audité** : ajout des 6 fichiers sanitisés sous `configs/ntfy/` (scripts sans extension avec `#!/usr/bin/env bash`, validés avec `bash -n`) et mise à jour de `.gitignore` (`*.stamp`, `*.bak`, `*.log`).
- **Rate limit `ntfy.sh` (`HTTP/2 429`)** : les tests répétés (cycles veille/réveil et connexions SSH rapprochées) peuvent épuiser le quota de messages (`r=0`, `retry-after`), bloquant temporairement les envois même si les hooks locaux s'exécutent sans erreur.
- **Logs privilégiés** : les hooks exécutés par `root` peuvent ne pas être visibles sans `sudo` ou sans redirection explicite.

---

## Bonnes pratiques de sécurité appliquées

- **Aucun secret en clair** : utilisation de variables d'environnement, de placeholders et de fichiers `.example` dans le dépôt.
- **Accès SSH durci** : authentification par clés SSH protégées par passphrase et réservations d'IP locales.
- **Exposition minimale** : accès distant géré via Tailscale (pas de port forwarding direct vers SSH sur le routeur).
- **Cloisonnement d'usage** : la station Kali est strictement dédiée aux laboratoires autorisés et aux exercices éducatifs.

---

## Cadre légal et éthique

Tous les outils, scripts et configurations liés à la cybersécurité dans ce dépôt sont utilisés exclusivement à des fins d'apprentissage personnel et sur des environnements de laboratoire autorisés (ex. Hack The Box).
```