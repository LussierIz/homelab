# Pipeline de notifications `ntfy` (Architecture & Automatisations)

Vitrine d'architecture illustrant la supervision, l'auto-réparation et la gestion d'état du home lab. Ce dépôt est documentaire (pas un installateur) et n'inclut aucun secret, token ni IP/Tailscale réel.

## Principes de conception
- **100 % sortant** : `/usr/local/bin/notify` sur `kazi` est le seul point de publication ; `ntfy-listener` est retiré (aucune commande entrante via `ntfy`)[cite: 4].
- **Séparation des rôles** : le MacBook n'émet plus d'alertes depuis ses fonctions `zsh` ; chaque hôte rapporte son état réel[cite: 3, 4].
- **Filtrage anti-doublon** : `kazi-ssh-flow-watch` cible uniquement le trafic SSH vers `kazi`, tandis que la Razer gère ses propres hooks (`boot`, `suspend`, `resume`) via SSH non-interactif (`BatchMode=yes`)[cite: 3, 4].

## Flux principaux
```text
[Razer - Kali]
  ├── razer-notify-boot.service ───────────┐
  ├── 99-ntfy-razer (pre/post sleep) ──────┼──► SSH (BatchMode) ─► kazi (/usr/local/bin/notify) ─► ntfy.sh
  └── razer-idle-sleep.timer (30m, SSH-safe)
                                                                     ▲
[kazi - Pi]                                                          │
  ├── kazi-ssh-flow-watch.service (dst: kazi port 22) ──────────────┤
  ├── ntfy-failure@.service (OnFailure: pihole-FTL, tailscaled) ───┼──► ntfy.sh
  ├── kazi-boot-notify.service ──────────────────────────────────────┤
  ├── kazi-healthcheck.timer (1h, seuils disque/CPU/RAM/OOM) ──────┤
  └── kazi-maintenance.timer (dim. 04h00) ───────────────────────────┘
```

## Périmètre des fichiers
- `kazi/` : hub `notify`, watcher SSH (`kazi-ssh-flow-watch` + unité `systemd`), et référence des automatisations (`maintenance`, `healthcheck`, `boot-notify`, `ntfy-failure@`)[cite: 4].
- `razer/` : hooks `systemd-sleep` (`99-ntfy-razer`), PAM (`sshd.snippet`, `razer-ssh-notify`), et référence des unités `boot` / `idle-sleep`[cite: 3].
- **Limites connues** : rate-limit `HTTP/2 429` sur `ntfy.sh` en cas de rafales, logs `root` visibles via `sudo journalctl`, et suivi des rotations d'IP côté client.