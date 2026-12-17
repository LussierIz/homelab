# Journal de dépannage (Troubleshooting)

Ce fichier regroupe les problèmes réseau et système courants rencontrés dans le home lab ainsi que les vérifications et solutions associées.

---

## Diagnostic rapide global (`tcheck`)

Avant de creuser un incident précis, la fonction `tcheck` sur le MacBook permet de vérifier d'un coup l'état de Tailscale (`tailscale status` et interface `100.x.x.x`), la joignabilité de `kazi`, la résolution/blocage DNS via Pi-hole et l'accessibilité de la machine de lab sur le LAN.

---

## 1. Kali Linux ne répond pas au ping ou au SSH

* **Symptômes** : timeout lors de la connexion SSH ou absence de réponse ICMP vers `192.168.X.20`.
* **Vérifications** :
  1. Lancer `tcheck` (ou vérifier manuellement que `kazi` et Pi-hole répondent bien) pour confirmer que le sous-réseau LAN est accessible.
  2. La station Kali est probablement en veille : envoyer un paquet **Wake-on-LAN** depuis le MacBook via `kazi`.
  3. Vérifier que le câble Ethernet est bien branché et que l'IP source du MacBook correspond toujours à l'IP autorisée sur Kali.

---

## 2. Wake-on-LAN (WoL) ne réveille pas la station Kali

* **Symptômes** : le paquet magique est envoyé sans erreur depuis `kazi`, mais le port SSH (22) reste fermé après le délai d'attente.
* **Causes possibles et solutions** :
  * Vérifier que l'option Wake-on-LAN est toujours activée dans le BIOS/UEFI et au niveau de l'interface réseau Linux sur Kali.
  * S'assurer que la station Kali est alimentée et connectée en **Ethernet (LAN)** (contrairement à `kazi` qui est en Wi-Fi).
  * Vérifier l'état de `kazi` (connexion Wi-Fi / Tailscale) et la concordance de l'adresse MAC cible.
  
---

## 3. Accès distant au LAN impossible via Tailscale

* **Symptômes** : impossible d'atteindre `192.168.X.0/24` hors du réseau local.
* **Vérifications** :
  1. Vérifier que Tailscale est actif sur le MacBook (`tcheck` ou `tailscale status`).
  2. Relancer avec l'acceptation des routes annoncées :
     ```bash
     tailscale up --accept-routes
     ```
  3. Vérifier sur `kazi` que la route du sous-réseau local est bien active et approuvée dans la console d'administration Tailscale.

---

## 4. Résolution DNS absente ou filtrage Pi-hole inactif

* **Symptômes** : plus de résolution de noms sur le LAN ou domaine publicitaire non bloqué.
* **Vérifications** :
  1. Tester la réponse directe de Pi-hole (`tcheck` ou `dig`) :
     ```bash
     dig @192.168.X.10 doubleclick.net +short
     ```
  2. Vérifier que le service `pihole-FTL` est bien démarré sur `kazi` (`sudo systemctl status pihole-FTL`).
  3. Vérifier que le serveur DHCP du routeur Archer AX23 distribue toujours l'IP de `kazi` comme serveur DNS.