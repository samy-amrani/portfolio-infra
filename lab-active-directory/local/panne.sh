#!/bin/bash
# Provoque une panne à diagnostiquer, présentée comme un ticket.
#   ./panne.sh 1 à 4    une panne précise
#   ./panne.sh hasard   une panne sans dire laquelle
#   ./panne.sh reparer  remet tout en ordre
cd "$(dirname "$0")" || exit 1
compte=elodie.legall
gpo='GPO-Verrouillage-10min'
utilisateurs='OU=Utilisateurs,DC=lab,DC=local'
groupes='OU=Groupes,DC=lab,DC=local'

dc() { docker compose exec -T dc01 "$@" >/dev/null 2>&1; }
srv() { docker compose exec -T srv01 "$@" >/dev/null 2>&1; }
lien_gpo() { # lien_gpo <OU à retirer> <OU à lier>
    dc sh -c 'export PASSWD="$MDP_ADMIN"
        id=$(samba-tool gpo listall | grep -B1 "display name : $1" | sed -n "s/^GPO *: //p")
        samba-tool gpo dellink "$2" "$id" -U Administrator
        samba-tool gpo setlink "$3" "$id" -U Administrator' sh "$gpo" "$1" "$2"
}
dns() { srv sh -c 'printf "search lab.local\nnameserver %s\noptions timeout:1 attempts:1\n" "$1" > /etc/resolv.conf' sh "$1"; }

panne=$1
[ "$panne" = hasard ] && panne=$((RANDOM % 4 + 1))
case $panne in
    1) for _ in 1 2 3; do srv sh -c 'echo mauvais | kinit "$1"' sh "$compte"; done ;;
    2) dc samba-tool group removemembers GRP-Comptabilite "$compte" ;;
    3) dns 10.30.1.99 ;;
    4) lien_gpo "$utilisateurs" "$groupes" ;;
    reparer)
        dc samba-tool user unlock "$compte"
        dc samba-tool group addmembers GRP-Comptabilite "$compte"
        dns 10.30.1.4
        lien_gpo "$groupes" "$utilisateurs"
        echo 'Tout est remis en ordre.'; exit ;;
    *) sed -n '2,5p' "$0"; exit 1 ;;
esac
srv kdestroy -A
case $1 in
    1) echo "Ticket : « Élodie Le Gall est certaine de son mot de passe, mais sa session est refusée. »" ;;
    2) echo "Ticket : « Élodie Le Gall ouvre sa session, mais n'a plus accès au partage Compta. »" ;;
    3) echo "Ticket : « Plus personne n'arrive à ouvrir une session depuis SRV01. »" ;;
    4) echo "Ticket : « Les sessions ne se verrouillent plus toutes seules après 10 minutes. »" ;;
    hasard) echo "Ticket : « Quelque chose ne va plus depuis ce matin. » À toi de trouver quoi." ;;
esac
