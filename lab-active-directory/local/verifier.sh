#!/bin/bash
# Contrôle le lab de bout en bout avec deux comptes temporaires, supprimés à la fin.
cd "$(dirname "$0")" || exit 1
mdp='Verif.Temporaire2027'
echecs=0

dc() { docker compose exec -T dc01 "$@"; }
srv() { docker compose exec -T srv01 "$@"; }
controle() { # controle "libellé" commande...
    local libelle=$1; shift
    if "$@" >/dev/null 2>&1; then echo "✅ $libelle"; else echo "❌ $libelle"; echecs=$((echecs + 1)); fi
}
non() { ! "$@"; }
contient() { local texte=$1; shift; "$@" 2>&1 | grep -qi -- "$texte"; }
session() { srv sh -c 'echo "$2" | kinit "$1"' sh "$1" "$2"; }
partage() { session "$1" "$mdp" && srv smbclient //srv01.lab.local/Compta --use-kerberos=required -c "$2"; }
nettoyer() { for compte in verif.compta verif.autre; do dc samba-tool user delete "$compte" >/dev/null 2>&1; done; srv kdestroy -A >/dev/null 2>&1; }
trap nettoyer EXIT

nettoyer
for compte in verif.compta verif.autre; do
    dc samba-tool user create "$compte" "$mdp" --userou=OU=Comptabilite,OU=Utilisateurs >/dev/null
done
dc samba-tool group addmembers GRP-Comptabilite verif.compta >/dev/null

controle 'DNS : SRV01 trouve le contrôleur de domaine' contient 'dc01.lab.local' srv host -t SRV _ldap._tcp.lab.local
[ "$echecs" -eq 0 ] || { echo 'Sans DNS, rien d’autre ne peut fonctionner : à réparer en premier.'; exit 1; }
controle 'SRV01 est membre du domaine' srv net ads testjoin
controle 'Les trois comptes du CSV existent' contient '^3$' dc sh -c 'samba-tool user list | grep -cxE "elodie.legall|jean.exemple|marie-helene.dexempl"'
controle 'Kerberos : le bon mot de passe ouvre la session' session verif.compta "$mdp"
controle 'Partage : un membre du groupe peut lire et écrire' partage verif.compta 'get budget-fictif.txt /tmp/verif; put /tmp/verif verif.txt; del verif.txt'
controle 'Partage : un autre compte est refusé' contient 'ACCESS_DENIED' partage verif.autre 'ls'
controle 'GPO : elle s’applique aux comptes de l’OU Utilisateurs' contient 'GPO-Verrouillage-10min' dc samba-tool gpo list verif.compta
for _ in 1 2 3; do session verif.autre 'Mauvais.MotDePasse' >/dev/null 2>&1; done
controle 'Verrouillage : bloqué après 3 mauvais mots de passe' non session verif.autre "$mdp"
dc samba-tool user unlock verif.autre >/dev/null
controle 'Déverrouillage : la session s’ouvre à nouveau' session verif.autre "$mdp"

[ "$echecs" -eq 0 ] && echo 'Tout fonctionne.' || { echo "$echecs contrôle(s) en échec."; exit 1; }
