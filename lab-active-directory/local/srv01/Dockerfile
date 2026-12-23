# Serveur membre du domaine : serveur de fichiers, qui reconnaît les comptes AD grâce à winbind
FROM debian:13-slim
ENV LANG=C.UTF-8
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        samba winbind libnss-winbind krb5-user smbclient samba-common-bin bind9-host \
    && rm -rf /var/lib/apt/lists/* \
    && sed -i -E 's/^(passwd|group):.*/& winbind/' /etc/nsswitch.conf
COPY smb.conf krb5.conf /modeles/
COPY demarrage.sh /demarrage.sh
CMD ["bash", "/demarrage.sh"]
