# Routeur & Plan d'adressage IP

Ce document détaille la configuration logique du routeur principal (**TP-Link Archer AX23**), la stratégie DHCP et les réservations d'adresses IP statiques du home lab.

---

## 1. Configuration générale du routeur

* **Modèle** : TP-Link Archer AX23 (Wi-Fi 6 / AX1800).
* **Rôle** : passerelle par défaut vers Internet, serveur DHCP du réseau local et point d'accès Wi-Fi.
* **Exposition externe (Zero Port Forwarding)** : aucun port (ni SSH, ni HTTP) n'est ouvert ou redirigé depuis Internet vers le LAN. Tout accès distant passe exclusivement par **Tailscale** via le Raspberry Pi (`kazi`).
* **DNS distribué par DHCP** : l'adresse DNS primaire attribuée aux clients du réseau local pointe vers le serveur **Pi-hole** hébergé sur `kazi` (`192.168.X.10` en exemple).

---

## 2. Stratégie DHCP & réservations statiques

Les équipements critiques du lab reçoivent une **réservation DHCP** (association fixe MAC ↔ IP) afin de garantir :
* La stabilité des règles de pare-feu et restrictions SSH (ex. IP du MacBook autorisée sur Kali).
* La fiabilité du Wake-on-LAN (WoL) et des scripts d'automatisation (`scp`, `ssh`, diagnostic réseau).
* Une résolution DNS cohérente pour tous les appareils du LAN via Pi-hole.

| Équipement | Connexion | Adresse IP (exemple) | Adresse MAC (exemple) | Rôle / Justification de la réservation |
| :--- | :--- | :--- | :--- | :--- |
| **TP-Link Archer AX23** | Passerelle | `192.168.X.1` | `00:XX:XX:XX:XX:01` | Passerelle par défaut et serveur DHCP. |
| **Raspberry Pi (`kazi`)** | LAN (Ethernet) | `192.168.X.10` | `00:XX:XX:XX:XX:10` | Serveur DNS (Pi-hole), Subnet Router Tailscale et relais WoL. |
| **Razer Blade (Kali Linux)** | LAN (Ethernet) | `192.168.X.20` | `00:XX:XX:XX:XX:20` | Cible WoL, transferts `.ovpn` (`scp`) et administration SSH. |
| **MacBook** | Wi-Fi / LAN | `192.168.X.30` | `00:XX:XX:XX:XX:30` | IP source autorisée pour les connexions SSH vers la station Kali. |
| **PlayStation 5** | Wi-Fi / LAN | `DHCP / Réservé` | — | Client de jeu standard. |
| **iPhone** | Wi-Fi | `DHCP` | — | Client mobile et tests d'applications. |

*(Note : les adresses IP et MAC ci-dessus sont des valeurs fictives anonymisées. Les vraies réservations sont conservées uniquement sur le routeur.)*

---

## 3. Maintenance & bonnes pratiques

* **Nouveaux équipements de lab** : attribuer une réservation DHCP avant de les intégrer dans des scripts ou règles SSH.
* **Sauvegarde de configuration** : exporter périodiquement la configuration du routeur (en local uniquement, hors dépôt Git).