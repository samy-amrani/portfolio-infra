# Un serveur Debian minimal, joignable en SSH par cle uniquement
FROM debian:13-slim

# python3 est necessaire : Ansible execute ses modules en Python sur le serveur
RUN apt-get update \
    && apt-get install -y --no-install-recommends openssh-server python3 python3-apt \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /run/sshd \
    && echo "PasswordAuthentication no" > /etc/ssh/sshd_config.d/lab.conf

COPY demarrage.sh /demarrage.sh
CMD ["sh", "/demarrage.sh"]
