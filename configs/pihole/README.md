# Pi-hole (DNS & Filtrage)

Documentation minimaliste de la configuration DNS et du filtrage publicitaire du home lab. Aucune donnée sensible, IP locale ou export de base de données n'est inclus.

## Rôle
- Résolution DNS et blocage publicitaire / télémétrie pour le réseau local (`<KAZI_LAN_IP>` distribué par DHCP via l'Archer AX23).
- Supervision des pannes de `pihole-FTL` via `systemd` (`OnFailure` -> `ntfy-failure@.service` sur `kazi`).

## Adlist utilisée
- Liste par défaut / principale :
  - `https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts`

## Paramètres généraux
- **Politique DNS** : configuration standard (aucune règle regex ou exception personnalisée).
- **Maintenance** : mise à jour de Gravity incluse dans la routine hebdomadaire (`kazi-maintenance.timer` sur `kazi`).