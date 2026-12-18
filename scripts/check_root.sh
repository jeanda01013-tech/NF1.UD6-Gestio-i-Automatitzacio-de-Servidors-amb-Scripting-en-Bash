#!/bin/bash
# =============================================================================
# Script:      check_root.sh
# Descripció:  Comprova si l'script s'executa amb privilegis de superusuari
#              (UID = 0). Si és root, mostra l'usuari actual i el directori
#              de treball.
# Autoria:     [Nom de l'alumne] - EverPia Consulting
# Data:        2026-12-18
# Ús:          sudo ./check_root.sh
# Codis:       0 = executat com a root | 1 = sense privilegis de root
# =============================================================================

uid_actual=$(id -u)

if [ "$uid_actual" -ne 0 ]; then
    echo "Error: Aquest script requereix privilegis de superusuari."
    exit 1
fi

usuari_actual=$(whoami)
echo "Usuari actual: $usuari_actual"
echo "Directori de treball: $PWD"
exit 0
