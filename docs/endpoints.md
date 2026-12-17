# Équipements terminaux (Endpoints)

Ce document décrit le rôle, la configuration réseau et l'usage quotidien des différents appareils connectés au home lab.

---

## 1. MacBook (Poste d'administration & prise de notes)

* **Rôle** : station de travail principale pour le développement, l'administration SSH et la gestion de la documentation.
* **Outils principaux** : `iTerm2`, `zsh`, `tmux`, `SSH` / `SCP`, `Xcode`, éditeurs terminal (`vim`/`nano`) et VS Code.
* **Automatisation locale (`~/.zshrc`)** :
  * Diagnostic rapide de Tailscale, de la joignabilité de `kazi` et de la résolution DNS Pi-hole.
  * Réveil à distance (`Wake-on-LAN`) et mise en veille SSH de la station Kali.
  * Transfert sécurisé des fichiers `.ovpn` vers Kali via `scp`.
* **Prise de notes** : centralisation des fiches de révision, modules et captures d'écran dans `~/Documents/htb` (`notes/modules/`, `notes/tools/`, `captures/`).

---

## 2. Razer Blade — Kali Linux (Station de lab & cybersécurité)

* **Installation** : Kali Linux en **bare-metal** (machine dédiée, séparée de l'environnement quotidien).
* **Connectivité** : reliée en **LAN (Ethernet)** pour garantir une latence stable et le bon fonctionnement du Wake-on-LAN.
* **Sécurité d'accès** :
  * Authentification SSH par clé protégée par passphrase.
  * Accès SSH **restreint à l'adresse IP du MacBook uniquement**.
  * Connexion aux laboratoires autorisés (ex. Hack The Box) via des fichiers OpenVPN (`.ovpn`) isolés dans `~/htb/vpn`.
* **Organisation de travail (`~/htb`)** : structurée en `machines/`, `challenges/`, `tools/` et `vpn/` pour conserver les sorties d'énumération (`nmap`, `gobuster`, `whatweb`, etc.) par cible.

---

## 3. iPhone (Client mobile & tests)

* **Rôle** : appareil mobile quotidien, réception des notifications `ntfy.sh` et tests d'applications iOS développées avec Xcode.
* **Accès distant** : intégré au réseau Tailscale pour accéder au home lab en déplacement si nécessaire.

---

## 4. PlayStation 5 (Console de jeu)

* **Rôle** : équipement personnel dédié au jeu, totalement indépendant du workflow de laboratoire et d'administration.
* **Réseau** : client standard du LAN bénéficiant du filtrage DNS centralisé via Pi-hole.