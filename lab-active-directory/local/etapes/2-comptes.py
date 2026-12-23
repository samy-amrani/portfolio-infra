#!/usr/bin/env python3
"""Étape 2, sur DC01 : crée les comptes à partir du même CSV que mon script PowerShell.

Mêmes règles : identifiant prenom.nom sans accents, compte créé DÉSACTIVÉ, mot de passe
aléatoire à changer, OU et groupes vérifiés avant. Avec --simulation, rien n'est créé.
"""
import csv
import re
import subprocess
import sys
import unicodedata

SIMULATION = "--simulation" in sys.argv
RACINE = ",DC=lab,DC=local"


def samba(*arguments):
    r = subprocess.run(["samba-tool", *arguments], capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError((r.stderr or r.stdout).strip().splitlines()[-1])
    return r.stdout.splitlines()


def identifiant(prenom, nom):
    texte = unicodedata.normalize("NFD", f"{prenom}.{nom}".lower())
    return re.sub(r"[^a-z0-9.\-]", "", texte)


comptes = {c.lower() for c in samba("user", "list")}
groupes_ad = {g.lower() for g in samba("group", "list")}
ous = {o.lower() for o in samba("ou", "list", "--full-dn")}


def traiter(ligne):
    if not all((ligne[c] or "").strip() for c in ("Prenom", "Nom", "OU")):
        return "", "Erreur : champ manquant"
    complet = identifiant(ligne["Prenom"], ligne["Nom"])
    sam = complet[:20]  # limite historique de Windows pour l'identifiant court
    groupes = [g.strip() for g in ligne["Groupes"].split("|") if g.strip()]
    if sam in comptes:
        return sam, "Existe déjà"
    absents = [g for g in groupes if g.lower() not in groupes_ad]
    if ligne["OU"].lower() not in ous:
        absents.append(ligne["OU"])
    if absents:
        return sam, f"Erreur : introuvable ({', '.join(absents)})"
    if SIMULATION:
        return sam, "Simulation : serait créé"
    samba("user", "create", sam, "--random-password", "--must-change-at-next-login",
          f"--given-name={ligne['Prenom']}", f"--surname={ligne['Nom']}",
          f"--department={ligne['Service']}", f"--job-title={ligne['Fonction']}",
          f"--userou={ligne['OU'].removesuffix(RACINE)}")
    samba("user", "disable", sam)
    for groupe in groupes:
        samba("group", "addmembers", groupe, sam)
    return sam, f"Créé, désactivé ({', '.join(groupes)})"


with open("/donnees/exemple_utilisateurs.csv", encoding="utf-8-sig", newline="") as fichier:
    for ligne in csv.DictReader(fichier, delimiter=";"):
        try:
            sam, statut = traiter(ligne)
        except RuntimeError as erreur:
            sam, statut = "", f"Erreur : {erreur}"
        print(f"{ligne['Prenom']} {ligne['Nom']}".strip().ljust(30), sam.ljust(22), statut)
