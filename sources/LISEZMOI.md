# Sources de GSX-R1000R 400 ch

| Fichier | Rôle |
|---|---|
| `verifier.pl` | copie en Perl de `../archive/setup.lua` : l'applique au `.DYN` d'origine |

Extraire le `.DYN` d'origine (depuis la racine d'open-kt ; si l'entrée est déjà masquée par
un mod, le dossier extrait s'appelle `#OMMON`) :

```sh
perl tools/pkgextract.pl TT3/WIN32/PKG/CHUNK_0/CHUNK_0_PART0000.PKG out 'GSXR1000R\.DYN$'
perl verifier.pl out/COMMON/TUNING/BIKES/1000/GSXR1000R.DYN                       # défaut
perl verifier.pl out/COMMON/TUNING/BIKES/1000/GSXR1000R.DYN 250 origine 4 380     # autres options
```

Avec les options par défaut, le résultat ne diffère du `.DYN` de la v1 que par la place de
la ligne `Simulation Max Speed KMH`. Les fins de ligne CRLF sont gardées.

Archive : depuis `../archive/`, zipper le contenu (avec `mod.toml` à la racine) en
`gsxr1000_400ch-<version>.zip`.
