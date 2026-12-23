#!/bin/bash
# Premier démarrage : crée le domaine lab.local (équivalent de Install-ADDSForest). Ensuite : le relance.
set -e
if [ ! -f /var/lib/samba/private/sam.ldb ]; then
    samba-tool domain provision --realm=LAB.LOCAL --domain=LAB --server-role=dc \
        --dns-backend=SAMBA_INTERNAL --host-ip=10.30.1.4 --adminpass="$MDP_ADMIN" \
        --option="dns forwarder = 127.0.0.11"
fi
cp /var/lib/samba/private/krb5.conf /etc/krb5.conf
# Un contrôleur de domaine s'interroge lui-même pour le DNS
printf 'search lab.local\nnameserver 127.0.0.1\n' > /etc/resolv.conf
exec samba --foreground --no-process-group --debug-stdout
