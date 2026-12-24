# Mod GSX-R1000R 400 ch

> **Version actuelle : 2, format 2**, dans `archive/` (`gsxr1000_400ch-2.zip`), avec options
> (puissance, boîte, transmission finale, vitesse maxi). Ce fichier, `patch.sh` et
> `installer.pl` décrivent l'ancienne installation format 1, avec les rapports de boîte
> d'origine (la zip v1, elle, avait déjà la boîte décalée).

Passe la Suzuki GSX-R1000R de ~199 ch à 400 ch, avec une transmission allongée pour
exploiter la puissance (~410 km/h au rupteur en 6e au lieu de ~330).

> **Non testé en jeu.** Les valeurs sont calculées à partir des fichiers du jeu.
> Faire une sauvegarde, et rester hors ligne (classements en ligne).

## Fichiers à placer

`<JEU>` = dossier d'installation (celui qui contient `TT3.exe`).

| Fichier du mod | À placer dans | Nom à garder |
|---|---|---|
| `Common/Tuning/BIKES/1000/GSXR1000R.DYN` | `<JEU>/Common/Tuning/BIKES/1000/` | `GSXR1000R.DYN` |

Les dossiers `BIKES/1000/` n'existent pas dans un jeu vierge : les créer dans le dossier
`Common/Tuning/` existant (ne pas créer un second `COMMON` ou `TUNING` à côté).

## Modification obligatoire du PKG

Le fichier en vrac n'est lu que si l'original est masqué dans l'archive (1 octet).

| Fichier à modifier | Entrée | Octet | Avant | Après |
|---|---|---|---|---|
| `<JEU>/WIN32/PKG/CHUNK_0/CHUNK_0_PART0000.PKG` | `COMMON\TUNING\BIKES\1000\GSXR1000R.DYN` | `0xF0F5` (61685) | `43` (`C`) | `23` (`#`) |

L'offset a été relevé sur la version du jeu de ce dépôt ; les deux commandes ci-dessous
cherchent l'entrée par son nom et ne dépendent pas de l'offset.

**Ordre à respecter : copier le fichier d'abord, masquer ensuite.** Une entrée masquée
sans fichier en vrac fait planter le jeu.

## Installation automatique

Sous Linux/Proton, sans Perl (jeu dans `/mnt/proton/TT3` par défaut) :

```sh
./patch.sh                       # copie le .DYN et masque l'entrée du PKG
./patch.sh --retirer             # restaure le PKG et supprime le .DYN
./patch.sh /autre/dossier        # autre emplacement du jeu
```

Ou avec Perl, sur n'importe quel système :

```sh
perl installer.pl "<JEU>"              # copie le .DYN et masque l'entrée du PKG
perl installer.pl "<JEU>" --retirer    # restaure le PKG et supprime le .DYN
```

Équivalent manuel avec les outils du dépôt, après avoir copié le fichier :

```sh
perl tools/pkghide.pl "<JEU>/WIN32/PKG/CHUNK_0/CHUNK_0_PART0000.PKG" 'COMMON\TUNING\BIKES\1000\GSXR1000R.DYN'
# retour en arrière : même commande suivie de --restore, puis supprimer le .DYN
```

Une vérification des fichiers par Steam annule le masquage : relancer l'installation.

## Ce qui change

| Propriété (`GamePlay::GPVehicleSDK`) | Origine | Mod |
|---|---|---|
| `Engine Peak torque` | 117.6 | 236.5 |
| `Gearbox final ratio` | 4.373 | 3.52 |
| `Simulation Max Speed KMH` | 335 (hérité de `BASE1000.DYN`) | 450 |

Le reste (régime maxi 1560 rad/s ≈ 14 900 tr/min, forme de la courbe de couple, rapports
de boîte, masse, châssis) est d'origine.

Calcul : la puissance est `couple × régime`. La courbe d'origine culmine au point P11
(85,9 % du régime, 92,83 % du couple), soit 1340 rad/s × 109,2 N·m = 146,3 kW = 198,9 ch,
cohérent avec la vraie moto. Pour 400 ch (294,2 kW) : 117,6 × 400 / 198,9 = 236,5 N·m,
pic de puissance toujours vers 12 800 tr/min.

## Limites

- **Toutes les GSX-R1000R sont touchées** : les archétypes `SZK001` à `SZK005` partagent
  ce `.DYN`, y compris celles pilotées par l'IA.
- Les pièces montées (échappement, ECU…) peuvent s'ajouter au couple du `.DYN` : la
  puissance réelle en jeu peut dépasser 400 ch selon les améliorations.
- La puissance affichée dans les menus n'est pas garantie de suivre.
- Emplacement du fichier en vrac : `Common/Tuning/` est le dossier retenu par la doc du
  dépôt, pas encore confirmé en jeu pour un `.DYN`. Si la moto reste d'origine, essayer
  `<JEU>/WIN32/TUNING/BIKES/1000/GSXR1000R.DYN`.
- Si la vitesse plafonne malgré tout, baisser encore `Gearbox final ratio` ou monter
  `Simulation Max Speed KMH`.
