#!/bin/bash
# Étape 4, sur DC01 : GPO de verrouillage de la session après 10 minutes, liée à l'OU Utilisateurs.
set -e
nom='GPO-Verrouillage-10min'
cible='OU=Utilisateurs,DC=lab,DC=local'
export PASSWD="$MDP_ADMIN"   # lu par samba-tool

guid() { samba-tool gpo listall | awk -v nom="$nom" '/^GPO/ {g=$3} /^display name/ {sub(/^[^:]*: /, ""); if ($0 == nom) print g}'; }
[ -n "$(guid)" ] || samba-tool gpo create "$nom" -U Administrator
id=$(guid)

# Les mêmes réglages que dans le script Windows (4-Partage-Gpo.ps1)
samba-tool gpo load "$id" --content=/lab/gpo-verrouillage.json -U Administrator
samba-tool gpo getlink "$cible" | grep -q "$id" || samba-tool gpo setlink "$cible" "$id" -U Administrator
samba-tool gpo getlink "$cible"
