# Contrôleur de domaine : Samba fournit l'annuaire, Kerberos, le DNS et SYSVOL
FROM debian:13-slim
ENV LANG=C.UTF-8
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        samba-ad-dc samba-ad-provision samba-dsdb-modules samba-vfs-modules winbind krb5-user smbclient bind9-host \
    && rm -rf /var/lib/apt/lists/* /etc/samba/smb.conf
COPY demarrage.sh /demarrage.sh
CMD ["bash", "/demarrage.sh"]
