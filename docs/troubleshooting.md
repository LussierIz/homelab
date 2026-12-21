# Journal de dépannage (Troubleshooting)

Ce fichier regroupe les problèmes réseau et système courants rencontrés dans le home lab ainsi que les vérifications et solutions associées.

---

## Diagnostic rapide global (`tcheck`)

Avant de creuser un incident précis, la fonction `tcheck` (ou `tailscale_check.zsh` / `troubleshoot.zsh` dans `functions/`) sur le MacBook permet de vérifier d'un coup l'état de Tailscale (`tailscale status` et interface `100.x.x.x`), la joignabilité de `kazi`, la résolution/blocage DNS via Pi-hole et l'accessibilité de la machine de lab sur le LAN.

---

## 1. Kali Linux ne répond pas au ping ou au SSH

- **Symptômes** : timeout lors de la connexion SSH ou absence de réponse ICMP vers la station `razer`.
- **Vérifications** :
  1. Lancer `tcheck` (ou vérifier manuellement que `kazi` et Pi-hole répondent bien) pour confirmer que le sous-réseau LAN est accessible.
  2. La station Kali est probablement en veille : envoyer un paquet **Wake-on-LAN** depuis le MacBook via `kazi` (`rwol.zsh`).
  3. Vérifier que le câble Ethernet est bien branché et que l'accès SSH (LAN / Tailscale) n'est pas bloqué.

---

## 2. Wake-on-LAN (WoL) ne réveille pas la station Kali

- **Symptômes** : le paquet magique est envoyé sans erreur depuis `kazi`, mais le port SSH (22) reste fermé après le délai d'attente.
- **Causes possibles et solutions** :
  - Vérifier que l'option Wake-on-LAN est toujours activée dans le BIOS/UEFI et au niveau de l'interface réseau Linux sur Kali.
  - S'assurer que la station Kali est alimentée et connectée en **Ethernet (LAN)** (contrairement à `kazi` qui est en Wi-Fi).
  - Vérifier l'état de `kazi` (connexion Wi-Fi / Tailscale) et la concordance de l'adresse MAC cible (`<RAZER_MAC>`).

---

## 3. Accès distant au LAN impossible via Tailscale

- **Symptômes** : impossible d'atteindre `<LAN_SUBNET>` hors du réseau local.
- **Vérifications** :
  1. Vérifier que Tailscale est actif sur le MacBook (`tcheck` ou `tailscale status`).
  2. Relancer avec l'acceptation des routes annoncées :
     ```bash
     tailscale up --accept-routes
     ```
  3. Vérifier sur `kazi` que le Subnet Router / Exit Node est actif et que la route est approuvée dans la console Tailscale.

---

## 4. Résolution DNS absente ou filtrage Pi-hole inactif

- **Symptômes** : plus de résolution de noms sur le LAN ou domaine publicitaire non bloqué.
- **Vérifications** :
  1. Tester la réponse directe de Pi-hole (`tcheck` ou `dig`) :
     ```bash
     dig @<KAZI_LAN_IP> doubleclick.net +short
     ```
  2. Vérifier que le service `pihole-FTL` est bien démarré sur `kazi` (`sudo systemctl status pihole-FTL`) et vérifier l'état via `ntfy-failure@.service`.
  3. Vérifier que le serveur DHCP du routeur Archer AX23 distribue toujours l'IP de `kazi` comme serveur DNS (`StevenBlack/hosts`).

---

## 5. Rate limit `ntfy.sh` (`HTTP/2 429`) et silence des hooks

- **Symptômes** : aucune nouvelle notification n'apparaît sur `ntfy.sh` malgré un cycle de veille/réveil, une connexion SSH ou un `curl -X POST` ; `journalctl` sans `sudo` affiche `-- No entries --` côté Razer.
- **Causes possibles et solutions** :
  - Vérifier les en-têtes `ratelimit` / `retry-after` : un quota épuisé (`r=0`) bloque temporairement les publications même si les hooks locaux réussissent.
  - Éviter de relancer des tests en boucle pendant le cooldown ; centraliser les envois via `/usr/local/bin/notify` sur `kazi` et respecter les fichiers `.stamp` (exclus du dépôt via `.gitignore`).
  - Consulter les journaux `systemd-suspend` avec `sudo` ou écrire vers un fichier de log dédié (ex. `/var/log/razer-ntfy-sleep.log`).

---

## 6. Allocation d'IP instable sur le MacBook (rotation fréquente)

- **Symptômes** : l'adresse IP LAN du MacBook change régulièrement, ce qui casse les filtres/exclusions basés sur l'IP source (notamment `<IGNORED_LAN_IP>` dans `kazi-ssh-flow-watch`) ou les règles d'accès locales.
- **Causes possibles et solutions** :
  - Activer une réservation DHCP fixe (MAC ↔ IP) sur le routeur Archer AX23 pour le MacBook, en vérifiant que l'adresse MAC utilisée n'est pas masquée par une adresse privée aléatoire.
  - Sur macOS (*Réglages Système > Réseau > Wi-Fi > Détails*), vérifier le réglage d'adresse Wi-Fi privée afin qu'il reste cohérent avec la réservation LAN.
  - Côté `kazi-ssh-flow-watch`, privilégier l'identification via Tailscale (`tailscale whois` / nom de nœud) ou mettre à jour les exclusions d'IP plutôt que de dépendre uniquement d'une IP DHCP volatile.

---

## 7. Préparation Git et audit du pipeline `ntfy`

- **Vérifications avant `git add` / `commit`** :
  1. Confirmer la structure sous `configs/ntfy/` (`kazi/scripts`, `kazi/systemd`, `razer/pam`, `razer/scripts`, `razer/systemd`).
  2. Valider la syntaxe des scripts avec `bash -n`.
  3. S'assurer qu'aucun secret, clé SSH, `.bak`, `.log`, `.stamp` ou IP/topic réel ne subsiste (`grep` + `.gitignore`), et éviter de figer des IP LAN volatiles dans les scripts versionnés.