#!/bin/bash
# =============================================================================
# Script:      backup_servidor.sh
# Descripció:  Fa una còpia de seguretat comprimida (.tar.gz) d'un directori
#              del servidor, amb la data i l'hora al nom de l'arxiu.
# Autoria:     [Nom de l'alumne] - EverPia Consulting
# Data:        2026-12-18
# Ús:          sudo ./backup_servidor.sh <directori_origen> <directori_desti>
#              Exemple: sudo ./backup_servidor.sh /etc /var/backups
# Codis:       0 = còpia correcta | 1 = arguments incorrectes
#              2 = l'origen no existeix | 3 = no es pot crear el destí
#              4 = error en crear la còpia
# =============================================================================

# 1. Validació d'arguments
if [ $# -ne 2 ]; then
    echo "Ús: ./backup_servidor.sh <directori_origen> <directori_desti>"
    exit 1
fi

directori_origen="$1"
directori_desti="$2"

if [ ! -d "$directori_origen" ]; then
    echo "Error: El directori d'origen $directori_origen no existeix."
    exit 2
fi

# 2. Creació del directori destí si cal
if [ ! -d "$directori_desti" ]; then
    echo "El directori destí $directori_desti no existeix. Es crea..."
    if ! mkdir -p "$directori_desti"; then
        echo "Error: No s'ha pogut crear el directori $directori_desti."
        exit 3
    fi
fi

# 3. Nom de l'arxiu amb data i hora
data=$(date +%Y%m%d_%H%M%S)
nom_backup="backup_${data}.tar.gz"
ruta_backup="$directori_desti/$nom_backup"

# 4. Creació de la còpia comprimida
#    -C canvia al directori pare per no desar rutes absolutes a l'arxiu
directori_pare=$(dirname "$directori_origen")
nom_directori=$(basename "$directori_origen")

echo "Iniciant còpia de $directori_origen ..."
if tar -czf "$ruta_backup" -C "$directori_pare" "$nom_directori" 2>/dev/null; then
    mida_backup=$(du -h "$ruta_backup" | cut -f1)
    echo "Còpia de seguretat creada correctament: $ruta_backup ($mida_backup)"
    exit 0
else
    echo "Error: No s'ha pogut crear la còpia de seguretat."
    rm -f "$ruta_backup"
    exit 4
fi
