#!/bin/bash
# =============================================================================
# Script:      manteniment_sistema.sh
# Descripció:  Manteniment automàtic del servidor: neteja de fitxers
#              temporals antics de /tmp i control de l'espai en disc de la
#              partició arrel. Tota la sortida es registra al log.
#              Preparat per executar-se amb cron.
# Autoria:     [Nom de l'alumne] - EverPia Consulting
# Data:        2026-12-18
# Ús:          sudo ./manteniment_sistema.sh
# Log:         /var/log/manteniment_sox.log
# =============================================================================

fitxer_log="/var/log/manteniment_sox.log"
llindar_disc=80
dies_antiguitat=7

# -----------------------------------------------------------------------------
# Funció: escriure_log
# Afegeix (>>) una línia al log precedida de la data i hora actuals.
# -----------------------------------------------------------------------------
escriure_log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $1" >> "$fitxer_log"
}

# Cal ser root per escriure a /var/log i esborrar fitxers d'altres usuaris
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: Aquest script requereix privilegis de superusuari."
    exit 1
fi

escriure_log "[INFO] ===== Inici del manteniment del sistema ====="

# --- 1. Neteja de fitxers temporals ---
fitxers_antics=$(find /tmp -type f -mtime +$dies_antiguitat 2>/dev/null | wc -l)
find /tmp -type f -mtime +$dies_antiguitat -delete 2>/dev/null
escriure_log "[INFO] Neteja de /tmp: $fitxers_antics fitxers amb més de $dies_antiguitat dies esborrats."

# --- 2. Control d'espai en disc ---
# df --output=pcent / → "Use%\n 45%"; ens quedem amb el número
us_disc=$(df --output=pcent / | tail -n 1 | tr -dc '0-9')

if [ "$us_disc" -gt "$llindar_disc" ]; then
    escriure_log "[ALERTA] Espai en disc ocupat per sobre del ${llindar_disc}% (Ús actual: ${us_disc}%)"
else
    escriure_log "[INFO] Espai en disc correcte (Ús actual: ${us_disc}%)"
fi

escriure_log "[INFO] ===== Fi del manteniment del sistema ====="
exit 0

# --- Planificació amb cron ---
# Línia per afegir al crontab de root (sudo crontab -e) per executar l'script
# cada diumenge a les 02:00 hores:
# 0 2 * * 0 /usr/local/bin/manteniment_sistema.sh
