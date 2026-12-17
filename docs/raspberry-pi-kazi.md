# Raspberry Pi — `kazi`

`kazi` est le nœud central de l'infrastructure du home lab. Il fonctionne sous Raspberry Pi OS et regroupe les services réseau, l'accès distant sécurisé, la supervision et l'automatisation.

---

## 1. Services principaux

### Pi-hole (DNS & filtrage)
* **Rôle** : serveur DNS local pour l'ensemble du réseau (`Archer AX23` configuré pour distribuer son IP en DNS).
* **Fonction** : résolution centralisée et blocage des domaines publicitaires / de télémétrie.
* **Vérification rapide** : un test `dig` ciblant un domaine bloqué (ex. `doubleclick.net`) doit retourner `0.0.0.0`.

### Tailscale (Accès distant WireGuard)
* **Rôle** : réseau maillé chiffré permettant d'administrer le home lab depuis l'extérieur sans ouvrir de ports sur le routeur.
* **Configuration** :
  * **Subnet Router** : annonce le sous-réseau local (`192.168.X.0/24`) aux appareils distants autorisés.
  * **Exit Node** : disponible à la demande pour router le trafic sortant via la connexion domestique.
* **Usage côté client** : connexion avec `--accept-routes` pour atteindre les machines du LAN via `kazi`.

### Relais Wake-on-LAN (WoL)
* **Rôle** : connecté en **Wi-Fi**, `kazi` relaye les paquets magiques vers la station Kali Linux (reliée en Ethernet) afin de la réveiller à la demande depuis le MacBook ou à distance via Tailscale.
* **Commande type** : envoi d'un paquet magique via `wakeonlan <MAC_KALI>` déclenché à distance par SSH.

### `systemd` & Alertes `ntfy.sh`
* **Supervision** : exécution de scripts et services gérés par `systemd` pour suivre l'état de l'infrastructure.
* **Notifications** : envoi d'alertes en temps réel vers `ntfy.sh` via des requêtes HTTPS (`curl`).
* **Gestion des secrets** : l'URL et le topic `ntfy.sh` ne sont jamais inscrits en dur dans le dépôt ; ils sont chargés via un fichier d'environnement local (`EnvironmentFile`) exclu par `.gitignore`.

---

## 2. Administration & sécurité

* **Accès SSH** : authentification par clés SSH protégées par passphrase.
* **Mises à jour** : maintenance régulière du système (`apt update && apt upgrade`) et des listes Pi-hole (`pihole -g`).
* **Bonnes pratiques** : ne jamais exposer l'interface web d'administration de Pi-hole ni le port SSH directement sur Internet.