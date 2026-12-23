#!/bin/bash
# Étape 3, sur SRV01 : partage Compta, réservé au groupe GRP-Comptabilite.
set -e
# Droits sur le dossier : le groupe peut lire et modifier, les autres n'ont rien
mkdir -p /partages/Compta
chgrp GRP-Comptabilite /partages/Compta
chmod 2770 /partages/Compta
[ -e /partages/Compta/budget-fictif.txt ] || echo 'Budget 2027 (fichier fictif)' > /partages/Compta/budget-fictif.txt
chgrp GRP-Comptabilite /partages/Compta/budget-fictif.txt
chmod 660 /partages/Compta/budget-fictif.txt

# Droits sur le partage : même groupe
cat > /etc/samba/partages.conf <<'FIN'
[Compta]
    path = /partages/Compta
    valid users = +LAB\GRP-Comptabilite
    read only = no
    create mask = 0660
    directory mask = 2770
FIN
smbcontrol smbd reload-config
ls -ld /partages/Compta
