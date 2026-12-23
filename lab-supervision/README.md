# Lab de supervision : Docker, Ansible, Prometheus, Grafana

**Statut : lab guidé, prise en main en cours.** Exercice de formation, en local, sans données réelles.

Deux serveurs Linux sont configurés automatiquement avec Ansible, puis surveillés avec Prometheus et Grafana. Quand un serveur tombe, une alerte se déclenche.

```mermaid
flowchart LR
    A[Ansible] -- SSH --> S1[srv1]
    A -- SSH --> S2[srv2]
    P[Prometheus] -- mesures :9100 --> S1
    P -- mesures :9100 --> S2
    G[Grafana] -- requêtes --> P
```

## Lancer le lab

Il faut Docker avec Compose. Tout le reste tourne dans des conteneurs.

```bash
ssh-keygen -t ed25519 -f cles/lab -N "" -C lab
docker compose up -d --build
docker compose run --rm --build ansible ansible-playbook playbook.yml
```

- Grafana : http://localhost:3000 (tableau « Mes serveurs »)
- Prometheus : http://localhost:9090 (cibles et alertes)

## Provoquer une panne

```bash
docker compose stop srv2     # l'alerte ServeurInjoignable part après environ une minute
docker compose start srv2    # le serveur revient, l'alerte s'éteint
```

## Test automatique

À chaque modification, GitHub Actions démarre le lab, lance le playbook deux fois (la seconde ne doit rien changer), éteint `srv2` et vérifie que l'alerte se déclenche.

## Organisation

| Dossier | Rôle |
|---------|------|
| `docker-compose.yml` | Décrit les serveurs, Prometheus et Grafana |
| `serveur/` | Image Debian avec accès SSH par clé |
| `ansible/` | Inventaire, playbook et modèles de configuration |
| `prometheus/` | Relevé des mesures et règles d'alerte |
| `grafana/` | Source de données et tableau de bord, chargés au démarrage |

## Limites

- Les serveurs sont des conteneurs : ils partagent le processeur et la mémoire de la même machine, donc ces deux courbes se ressemblent.
- Connexion SSH en `root` et vérification d'empreinte désactivée : acceptable pour un lab local, pas en production.
- Les alertes s'affichent dans Prometheus et Grafana, sans envoi de mail.

## Arrêter

```bash
docker compose down      # ajouter -v pour effacer aussi l'historique des mesures
```
