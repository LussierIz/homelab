# Tailscale (Réseau privé / VPN Mesh)

Documentation minimaliste du réseau Tailscale du home lab. Aucune IP Tailscale réelle (`100.x.y.z`), clé d'authentification (`tskey-*`) ni identifiant de compte n'est incluse.

## Rôle
- Accès distant sécurisé et chiffré entre les appareils sans exposition de ports sur le routeur.
- **`kazi`** (`<KAZI_TAILSCALE_IP>`) agit à la fois comme **Exit Node** et **Subnet Router** pour accéder au réseau local (`<LAN_SUBNET>`) et router le trafic sortant à distance.
- Supervision de la disponibilité du démon `tailscaled` via `systemd` (`OnFailure` -> `ntfy-failure@.service` sur `kazi`).

## Topologie du tailnet
- **`kazi`** (`<KAZI_TAILSCALE_IP>`) : Raspberry Pi (Exit Node, Subnet Router, DNS Pi-hole, hub `ntfy`).
- **`razer`** (`<RAZER_TAILSCALE_IP>`) : machine Kali Linux pour les labs (connectée en LAN/Ethernet, hooks `ntfy` en SSH `BatchMode=yes`).
- **Poste principal / mobile** : accès administrateur SSH, routage des routes LAN (`--accept-routes`) et sortie via l'exit node au besoin.

## Paramètres généraux
- **Politique ACL** : configuration par défaut de Tailscale (aucune règle personnalisée).
- **Authentification** : gérée via le plan de contrôle Tailscale (aucun secret dans ce dépôt).