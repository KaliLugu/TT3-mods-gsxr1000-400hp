#!/usr/bin/env bash
# Installe (ou retire) le mod GSX-R1000 400 ch. Aucune dependance hors outils de base.
#   ./patch.sh                    installe dans /mnt/proton/TT3
#   ./patch.sh --retirer          desinstalle
#   ./patch.sh /autre/dossier [--retirer]
set -euo pipefail

GAME=/mnt/proton/TT3; REMOVE=0
for a in "$@"; do if [ "$a" = --retirer ]; then REMOVE=1; else GAME=$a; fi; done

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
SRC="$HERE/Common/Tuning/BIKES/1000/GSXR1000R.DYN"
TAIL='OMMON\TUNING\BIKES\1000\GSXR1000R.DYN'      # nom de l'entree sans son 1er caractere

die() { echo "ERREUR: $*" >&2; exit 1; }
sub() {  # sous-dossier existant quelle que soit la casse, sinon le nom demande
    local hit; hit=$(find "$1" -maxdepth 1 -mindepth 1 -iname "$2" -print -quit 2>/dev/null || true)
    echo "${hit:-$1/$2}"
}

[ -d "$GAME" ] || die "dossier du jeu introuvable: $GAME"
PKG=$(sub "$(sub "$(sub "$GAME" WIN32)" PKG)" CHUNK_0)/CHUNK_0_PART0000.PKG
[ -f "$PKG" ] || die "PKG introuvable: $PKG"
[ "$(head -c 4 "$PKG")" = PPKG ] || die "$PKG n'est pas un PPKG"
DIR=$(sub "$(sub "$(sub "$(sub "$GAME" Common)" Tuning)" BIKES)" 1000)
LOOSE="$DIR/GSXR1000R.DYN"

# l'index est au debut du fichier : on y cherche le nom, l'octet a changer est juste avant
mapfile -t HITS < <(head -c 4194304 "$PKG" | grep -aboF -- "$TAIL" | cut -d: -f1)
[ "${#HITS[@]}" -eq 1 ] || die "entree trouvee ${#HITS[@]} fois dans l'index (1 attendue)"
OFF=$((HITS[0] - 1))
CUR=$(dd if="$PKG" bs=1 skip="$OFF" count=1 2>/dev/null)
[ "$CUR" = C ] || [ "$CUR" = '#' ] || die "octet inattendu a l'offset $OFF: '$CUR'"
setbyte() { printf '%s' "$1" | dd of="$PKG" bs=1 seek="$OFF" conv=notrunc 2>/dev/null; }

if [ "$REMOVE" -eq 1 ]; then
    setbyte C
    rm -f "$LOOSE"
    echo "Mod retire : entree du PKG restauree, $LOOSE supprime."
else
    [ -f "$SRC" ] || die "fichier du mod introuvable: $SRC"
    mkdir -p "$DIR"
    cp "$SRC" "$LOOSE"                 # le fichier d'abord
    cmp -s "$SRC" "$LOOSE" || die "copie incomplete vers $LOOSE"
    setbyte '#'                        # puis le masquage
    printf 'Mod installe : %s copie, entree du PKG masquee (octet 0x%X, etait "%s").\n' "$LOOSE" "$OFF" "$CUR"
fi
