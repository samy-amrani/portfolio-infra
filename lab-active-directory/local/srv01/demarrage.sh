#!/bin/bash
# Premier démarrage : joint SRV01 au domaine (équivalent de Add-Computer). Ensuite : relance les services.
set -e
# SRV01 utilise DC01 comme DNS : c'est comme ça qu'il trouve le domaine
printf 'search lab.local\nnameserver 10.30.1.4\noptions timeout:1 attempts:1\n' > /etc/resolv.conf
cp /modeles/krb5.conf /etc/krb5.conf
cp /modeles/smb.conf /etc/samba/smb.conf
touch /etc/samba/partages.conf
# DC01 peut mettre quelques secondes à être prêt : on réessaie
for essai in $(seq 30); do
    net ads testjoin >/dev/null 2>&1 && break
    net ads join -U "Administrator%$MDP_ADMIN" && break
    [ "$essai" -lt 30 ] || exit 1
    sleep 3
done
winbindd
exec smbd --foreground --no-process-group --debug-stdout
