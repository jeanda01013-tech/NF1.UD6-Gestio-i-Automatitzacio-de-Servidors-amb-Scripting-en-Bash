#!/bin/bash
# =============================================================================
# Script:      crea_usuari.sh
# Descripció:  Crea un usuari del sistema amb directori personal i shell
#              /bin/bash, i li assigna una contrasenya.
# Autoria:     [Nom de l'alumne] - EverPia Consulting
# Data:        2026-12-18
# Ús:          sudo ./crea_usuari.sh <usuari> <contrasenya>
# Codis:       0 = usuari creat | 1 = no és root | 2 = arguments incorrectes
#              3 = l'usuari ja existeix | 4 = error en crear l'usuari
# =============================================================================

# 1. Comprovació de privilegis
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: Aquest script requereix privilegis de superusuari."
    exit 1
fi

# 2. Validació del nombre d'arguments
if [ $# -ne 2 ]; then
    echo "Ús: ./crea_usuari.sh <usuari> <contrasenya>"
    exit 2
fi

nom_usuari="$1"
contrasenya="$2"

# 3-4. Comprovació d'existència de l'usuari
if id "$nom_usuari" &>/dev/null; then
    echo "L'usuari $nom_usuari ja existeix al sistema."
    exit 3
fi

# 5. Creació de l'usuari i assignació de contrasenya
if ! useradd -m -s /bin/bash "$nom_usuari"; then
    echo "Error: No s'ha pogut crear l'usuari $nom_usuari."
    exit 4
fi

echo "$nom_usuari:$contrasenya" | chpasswd

echo "Usuari $nom_usuari creat correctament."
exit 0
