# Pipeline de notifications `ntfy` (Architecture & Automatisations)

Vitrine d'architecture illustrant la supervision, l'auto-réparation et la gestion d'état du home lab. Ce dépôt est documentaire (pas un installateur) et n'inclut aucun secret, token, adresse MAC ni IP/Tailscale réel.

## Structure du dépôt
```text
configs/ntfy/
├── kazi/
│   ├── scripts/
│   │   ├── kazi-healthcheck
│   │   ├── kazi-maintenance
│   │   ├── kazi-ssh-flow-watch
│   │   └── notify
│   └── systemd/
│       ├── kazi-boot-notify.service
│       ├── kazi-healthcheck.service
│       ├── kazi-healthcheck.timer
│       ├── kazi-maintenance.service
│       ├── kazi-maintenance.timer
│       ├── kazi-ssh-flow-watch.service
│       └── ntfy-failure@.service
└── razer/
    ├── pam/
    │   └── sshd.snippet
    ├── scripts/
    │   ├── 99-ntfy-razer
    │   ├── razer-idle-sleep
    │   └── razer-ssh-notify
    └── systemd/
        ├── razer-idle-sleep.service
        ├── razer-idle-sleep.timer
        └── razer-notify-boot.service
```

## Placeholders utilisés
Les valeurs sensibles ou spécifiques à l'environnement sont remplacées par des placeholders :
- `<USER>` : utilisateur local / SSH sur `kazi` et `razer`.
- `<KAZI_LAN_IP>` / `<KAZI_TAILSCALE_IP>` : adresses IP LAN et Tailscale de `kazi`.
- `<IGNORED_LAN_IP>` : IP LAN ignorée par le filtre SSH de `kazi-ssh-flow-watch`.
- `<DEFAULT_TOPIC>` : topic `ntfy` par défaut utilisé en fallback si le fichier `topic.txt` est absent.

## Principes de conception
- **100 % sortant** : `/usr/local/bin/notify` sur `kazi` est le seul point de publication ; aucune commande entrante via `ntfy`.
- **Séparation des rôles** : chaque hôte rapporte son état réel et centralise ses scripts par rôle (`scripts/`, `systemd/`, `pam/`).
- **Relais & filtrage anti-doublon** : `kazi-ssh-flow-watch` cible uniquement le trafic SSH entrant vers `kazi`, tandis que la Razer centralise ses alertes via `razer-ssh-notify` (`/usr/local/bin/`), `99-ntfy-razer` (`/lib/systemd/system-sleep/`) et ses unités `systemd` (`razer-notify-boot.service`, `razer-idle-sleep.timer` / `razer-idle-sleep.service`) en SSH non-interactif (`BatchMode=yes`).
- **Hygiène & limites** : les fichiers locaux (`.env`, `topic.txt`, clés, `*.log`, `*.bak`, `*.stamp`) restent exclus via `.gitignore`, et des tests répétés peuvent déclencher un `HTTP/2 429` côté `ntfy.sh`.

## Flux principaux
```text
[Razer - Kali]
  ├── razer-notify-boot.service ───────────────────┐
  ├── razer-idle-sleep.timer ─► razer-idle-sleep ──┼──► SSH (BatchMode) ─► kazi (/usr/local/bin/notify) ─► ntfy.sh
  ├── razer-ssh-notify (via pam/sshd.snippet) ─────┤                                                        ▲
  └── 99-ntfy-razer (system-sleep veille/reprise) ─┘                                                        │
                                                                                                            │
[kazi - Pi]                                                                                                 │
  ├── kazi-ssh-flow-watch.service (dst: kazi port 22)   ────────────────────────────────────────────────────┤
  ├── ntfy-failure@.service (OnFailure: pihole-FTL, tailscaled)    ─────────────────────────────────────────┼──► ntfy.sh
  ├── kazi-boot-notify.service ─────────────────────────────────────────────────────────────────────────────┤
  ├── kazi-healthcheck.timer (1h, seuils disque/CPU/RAM/OOM)     ───────────────────────────────────────────┤
  └── kazi-maintenance.timer (dim. 04h00) ──────────────────────────────────────────────────────────────────┘
```