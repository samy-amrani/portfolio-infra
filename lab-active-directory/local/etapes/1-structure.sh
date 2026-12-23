#!/bin/bash
# Étape 1, sur DC01 : unités d'organisation, groupes de sécurité et règle de verrouillage des comptes.
# Peut être relancée sans créer de doublon.
set -e
racine='DC=lab,DC=local'

ou() { samba-tool ou list --full-dn | grep -qix "$1" || samba-tool ou add "$1"; }
ou "OU=Utilisateurs,$racine"
for service in Comptabilite Direction Support; do ou "OU=$service,OU=Utilisateurs,$racine"; done
ou "OU=Groupes,$racine"

for groupe in GRP-Comptabilite GRP-Direction GRP-Support-N2 GRP-Imprimante-RDC; do
    samba-tool group list | grep -qix "$groupe" || samba-tool group add "$groupe" --groupou=OU=Groupes
done

# 3 mauvais mots de passe = compte verrouillé pendant 15 minutes
samba-tool domain passwordsettings set --min-pwd-length=12 \
    --account-lockout-threshold=3 --account-lockout-duration=15 --reset-account-lockout-after=15

samba-tool ou list
