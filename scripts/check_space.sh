#!/bin/bash
# =============================================================================
# Script:      check_space.sh
# Descripció:  Rep la ruta d'un directori i mostra l'espai que ocupa
#              (comanda du -sh).
# Autoria:     [Nom de l'alumne] - EverPia Consulting
# Data:        2026-12-18
# Ús:          ./check_space.sh <directori>
# Codis:       0 = correcte | 1 = falta argument | 2 = el directori no existeix
# =============================================================================

if [ $# -eq 0 ]; then
    echo "Error: Cal indicar un directori."
    exit 1
fi

directori="$1"

if [ ! -d "$directori" ]; then
    echo "Error: El directori indicat no existeix."
    exit 2
fi

# du -sh retorna "<mida>\t<ruta>"; ens quedem només amb la mida
espai=$(du -sh "$directori" 2>/dev/null | cut -f1)

echo "L'espai ocupat pel directori $directori és de $espai bytes."
exit 0
