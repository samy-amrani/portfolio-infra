#!/bin/sh
# Autorise la cle SSH du lab
mkdir -p /root/.ssh
cp /cle.pub /root/.ssh/authorized_keys
chmod 700 /root/.ssh
chmod 600 /root/.ssh/authorized_keys

# Un conteneur n'a pas systemd : on relance l'agent s'il est deja installe
if [ -x /etc/init.d/prometheus-node-exporter ]; then
    service prometheus-node-exporter start
fi

# Garde le serveur SSH au premier plan : s'il s'arrete, le conteneur s'arrete
exec /usr/sbin/sshd -D
