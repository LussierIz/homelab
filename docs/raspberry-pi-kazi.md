# Raspberry Pi — `kazi`

`kazi` est le nœud central de l'infrastructure du home lab. Il fonctionne sous Raspberry Pi OS et regroupe les services réseau, l'accès distant sécurisé, la supervision, le pipeline de notifications `ntfy` et l'automatisation.

---

## 1. Services principaux

### Pi-hole (DNS & filtrage)
- **Rôle** : serveur DNS local pour l'ensemble du réseau (`Archer AX23` configuré pour distribuer son IP en DNS).
- **Fonction** : résolution centralisée et blocage des domaines publicitaires / de télémétrie.
- **Vérification rapide** : un test `dig` ciblant un domaine bloqué (ex. `doubleclick.net`) doit retourner `0.0.0.0`.

### Tailscale (Accès distant WireGuard)
- **Rôle** : réseau maillé chiffré permettant d'administrer le home lab depuis l'extérieur sans ouvrir de ports sur le routeur.
- **Configuration** :
  - **Subnet Router** : annonce le sous-réseau local (`192.168.X.0/24`) aux appareils distants autorisés.
  - **Exit Node** : disponible à la demande pour router le trafic sortant via la connexion domestique.
- **Usage côté client** : connexion avec `--accept-routes` pour atteindre les machines du LAN via `kazi`.

### Relais Wake-on-LAN (WoL)
- **Rôle** : connecté en **Wi-Fi**, `kazi` relaye les paquets magiques vers la station Kali Linux (reliée en Ethernet) afin de la réveiller à la demande depuis le MacBook ou à distance via Tailscale.
- **Commande type** : envoi d'un paquet magique via `wakeonlan <MAC_KALI>` déclenché à distance par SSH.

### `systemd`, Pipeline `ntfy` & Surveillance SSH
- **Point d'envoi centralisé** : `/usr/local/bin/notify` (versionné sous `configs/ntfy/kazi/usr/local/bin/notify` sans extension) publie vers `ntfy.sh` via `curl` en utilisant `<NTFY_TOPIC>` comme placeholder dans le dépôt.
- **Surveillance des flux SSH** : unité `kazi-ssh-flow-watch.service` et script `/usr/local/bin/kazi-ssh-flow-watch` (versionnés sous `configs/ntfy/kazi/`) basés sur `tcpdump` (port `22`), avec exclusion des IP locales/connues (placeholders `<MAC_LAN_IP>`, `<RAZER_LAN_IP>`, `<KAZI_LAN_IP>`, `<KAZI_TS_IP>`) et cooldown.
- **Réception des hooks Razer** : sert de cible SSH pour les alertes de veille/réveil (`99-ntfy-razer`) et d'ouverture de session PAM (`razer-ssh-notify`).
- **Gestion des secrets** : l'URL, le topic `ntfy.sh` et les fichiers d'environnement locaux (`EnvironmentFile`) ne sont jamais inscrits en dur dans le dépôt ; `.gitignore` exclut également les clés, journaux (`*.log`), sauvegardes (`*.bak`) et fichiers de cooldown (`*.stamp`).
- **Limites connues** : des tests répétés peuvent déclencher un `HTTP/2 429` (`r=0`, `retry-after`) côté `ntfy.sh`, et la rotation d'IP DHCP du MacBook peut nécessiter une mise à jour des exclusions ou l'usage de réservations/Tailscale.

---

## 2. Administration & sécurité

- **Accès SSH** : authentification par clés SSH protégées par passphrase.
- **Mises à jour** : maintenance régulière du système (`apt update && apt upgrade`) et des listes Pi-hole (`pihole -g`).
- **Validation des scripts** : vérification syntaxique (`bash -n`) et audit anti-secrets avant tout `git add` / `commit` sur `configs/ntfy/kazi/`.
- **Bonnes pratiques** : ne jamais exposer l'interface web d'administration de Pi-hole ni le port SSH directement sur Internet.