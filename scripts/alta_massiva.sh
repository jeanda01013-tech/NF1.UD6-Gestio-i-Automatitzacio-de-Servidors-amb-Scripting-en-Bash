#!/bin/bash
# =============================================================================
# Script:      alta_massiva.sh
# Descripció:  Dona d'alta usuaris de forma massiva a partir d'un fitxer de
#              text amb el format nom_usuari:contrasenya a cada línia.
# Autoria:     [Nom de l'alumne] - EverPia Consulting
# Data:        2026-12-18
# Ús:          sudo ./alta_massiva.sh <fitxer_usuaris>
# Codis:       0 = procés finalitzat | 1 = no és root
#              2 = falta argument o el fitxer no existeix
# =============================================================================

# --- Comprovació de privilegis ---
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: Aquest script requereix privilegis de superusuari."
    exit 1
fi

# --- Comprovació del fitxer d'entrada ---
if [ $# -ne 1 ]; then
    echo "Ús: ./alta_massiva.sh <fitxer_usuaris>"
    exit 2
fi

fitxer_usuaris="$1"

if [ ! -f "$fitxer_usuaris" ]; then
    echo "Error: El fitxer $fitxer_usuaris no existeix."
    exit 2
fi

# --- Comptadors ---
total_linies=0
usuaris_creats=0
usuaris_existents=0
linies_erronies=0

# -----------------------------------------------------------------------------
# Funció: processar_usuari
# Paràmetres: $1 = nom d'usuari, $2 = contrasenya
# Comprova si l'usuari existeix i, si no, el crea i li assigna la contrasenya.
# -----------------------------------------------------------------------------
processar_usuari() {
    local nom_usuari="$1"
    local contrasenya="$2"

    if [ -z "$nom_usuari" ] || [ -z "$contrasenya" ]; then
        echo "[ERROR] Línia amb format incorrecte (cal nom_usuari:contrasenya)."
        linies_erronies=$((linies_erronies + 1))
        return 1
    fi

    if id "$nom_usuari" &>/dev/null; then
        echo "[AVÍS] L'usuari $nom_usuari ja existeix al sistema."
        usuaris_existents=$((usuaris_existents + 1))
        return 0
    fi

    if useradd -m -s /bin/bash "$nom_usuari"; then
        echo "$nom_usuari:$contrasenya" | chpasswd
        echo "[OK] Usuari $nom_usuari creat correctament."
        usuaris_creats=$((usuaris_creats + 1))
    else
        echo "[ERROR] No s'ha pogut crear l'usuari $nom_usuari."
        linies_erronies=$((linies_erronies + 1))
        return 1
    fi
}

# --- Lectura del fitxer línia per línia ---
# IFS=':' separa els dos camps; "|| [ -n ... ]" processa l'última línia
# encara que el fitxer no acabi amb salt de línia.
while IFS=':' read -r nom_usuari contrasenya || [ -n "$nom_usuari" ]; do
    # Ignorem línies buides i comentaris
    if [ -z "$nom_usuari" ] || [[ "$nom_usuari" == \#* ]]; then
        continue
    fi
    # Eliminem un possible retorn de carro (fitxers creats a Windows)
    contrasenya="${contrasenya%$'\r'}"

    total_linies=$((total_linies + 1))
    processar_usuari "$nom_usuari" "$contrasenya"
done < "$fitxer_usuaris"

# --- Resum final ---
echo "----------------------------------------"
echo "Resum de l'alta massiva"
echo "Línies processades:  $total_linies"
echo "Usuaris creats:      $usuaris_creats"
echo "Usuaris ja existents: $usuaris_existents"
echo "Línies amb errors:   $linies_erronies"
echo "----------------------------------------"
exit 0
