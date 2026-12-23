#!/bin/bash
# Monte tout le lab d'un coup : domaine, structure, comptes, partage et GPO.
set -e
cd "$(dirname "$0")"
docker compose up -d --build --wait
docker compose exec -T dc01 bash /lab/1-structure.sh
docker compose exec -T dc01 python3 /lab/2-comptes.py
docker compose exec -T srv01 bash /lab/3-partage.sh
docker compose exec -T dc01 bash /lab/4-gpo.sh
echo 'Lab prêt. Contrôle complet : ./verifier.sh'
