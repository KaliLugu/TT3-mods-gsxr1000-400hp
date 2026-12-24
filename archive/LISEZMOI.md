# GSX-R1000R 400 ch (version 2)

Passe la Suzuki GSX-R1000R de ~199 ch à 400 ch, avec une boîte décalée et une transmission
finale allongée. La puissance, la boîte, la transmission finale et le plafond de vitesse se
règlent dans les options.

> **Non testé en jeu.** Rester hors ligne (classements en ligne).

Mod au **format 2** : `setup.lua` recalcule `COMMON/TUNING/BIKES/1000/GSXR1000R.DYN` à
l'installation, à partir du fichier du jeu. La v1 livrait ce fichier tout fait ; la v2 écrit
le même chemin, qui remplace donc celui de la v1 lors d'une mise à jour.

## Options

| Option | Défaut | Bornes | Propriété (`GamePlay::GPVehicleSDK`) | Origine |
|---|---|---|---|---|
| `puissance_ch` | 400 | 100 à 1000 | `Engine Peak torque` = 117,6 × ch / 198,9 | 117.6 (199 ch) |
| `boite` | `decalee` | `decalee`, `origine` | `Gearbox ratios` | 2.562, 2.052, 1.714, 1.500, 1.360, 1.269 |
| `rapport_final` | 3.52 | 2 à 6 | `Gearbox final ratio` | 4.373 |
| `vitesse_max_kmh` | 450 | 200 à 600 | `Simulation Max Speed KMH` | 335 (hérité de `BASE1000.DYN`) |

Boîte `decalee` : 2.052, 1.714, 1.500, 1.360, 1.269, 1. L'ancienne 1re disparaît, chaque
rapport prend la place du suivant, et la 6e est en prise directe (1,000).

Les valeurs par défaut donnent le même `.DYN` que la v1 : mêmes valeurs, seule la ligne
`Simulation Max Speed KMH` est placée un cran plus bas.

## Vitesse au rupteur (estimation)

Régime maxi de 1560 rad/s ; rayon de roue de 0,326 m, déduit des ~330 km/h d'origine en 6e.

| Réglage | 1re | 2e | 3e | 4e | 5e | 6e |
|---|---|---|---|---|---|---|
| jeu d'origine | 163 | 204 | 244 | 279 | 308 | 330 |
| défaut (`decalee`, 3.52) | 254 | 304 | 347 | 383 | 410 | 520 |
| `origine`, 3.52 | 203 | 254 | 304 | 347 | 383 | 410 |

Avec les réglages par défaut, la 6e ne peut pas atteindre le rupteur : la vitesse est
plafonnée à 450 km/h, et le freinage de l'air arrête sans doute la moto avant. En 1re, la
roue arrière reçoit 1,3 fois le couple d'origine (1,6 fois avec la boîte `origine`).

## Limites

- Toutes les GSX-R1000R (`SZK001` à `SZK005`) sont touchées, IA comprise : elles partagent ce `.DYN`.
- Les pièces montées (échappement, ECU…) peuvent ajouter du couple, donc dépasser la
  puissance choisie.
- La puissance affichée dans les menus peut ne pas suivre.
- Vitesse plafonnée trop tôt : baisser `rapport_final` ou monter `vitesse_max_kmh`.
