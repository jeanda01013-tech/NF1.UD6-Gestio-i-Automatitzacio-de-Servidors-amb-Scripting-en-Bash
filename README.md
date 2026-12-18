# NF1.UD6 · Gestió i Automatització de Servidors amb Scripting en Bash

**EverPia Consulting** · Repte: *Sistemes Bàsics Consultoria*
Autoria: [Nom de l'alumne] · Data: 2026-12-18

## Descripció de l'activitat

Com a tècnics júniors d'EverPia Consulting donem suport a clients sense equip
d'infraestructura propi. Moltes tasques del dia a dia (comprovacions, altes
d'usuaris, còpies de seguretat, neteja de temporals...) es feien a mà, cosa que
consumeix temps i provoca errors humans. Aquest repositori conté els scripts en
Bash que automatitzen aquests processos.

L'activitat té dues fases:

1. **Fase d'aprenentatge** (Blocs 1 i 2): control de flux, validació de
   paràmetres i gestió d'usuaris i grups.
2. **Fase de casos reals** (Bloc 3): còpies de seguretat, neteja de temporals,
   control d'espai en disc i planificació amb `cron`.

**Resultat d'aprenentatge:** RA5 · CA 5.5 – Executa operacions per a
l'automatització de tasques del sistema.

## Estructura del repositori

```
.
├── README.md                  ← aquest fitxer
├── documentacio.md            ← descripció de cada script i proves reals
├── IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/
│   └── 01…11_*.png            ← captures de la VM Ubuntu Server 24.04
└── scripts/
    ├── check_root.sh          ← Ex. 1.1  Comprovació de superusuari
    ├── check_space.sh         ← Ex. 1.2  Validació de paràmetres i espai
    ├── crea_usuari.sh         ← Ex. 2.1  Creació d'un usuari amb validacions
    ├── alta_massiva.sh        ← Ex. 2.2  Alta massiva d'usuaris des de fitxer
    ├── usuaris.txt            ←          Fitxer d'exemple per a l'Ex. 2.2
    ├── backup_servidor.sh     ← Ex. 3.1  Backup automatitzat amb data
    └── manteniment_sistema.sh ← Ex. 3.2  Manteniment i tasca programada
```

## Requisits

- Sistema GNU/Linux amb `bash`. Provat en una màquina virtual VirtualBox amb
  Ubuntu Server 24.04 LTS.
- Privilegis de `root` (o `sudo`) per als scripts que gestionen usuaris,
  escriuen a `/var/log` o fan còpies de directoris del sistema.
- Comandes utilitzades: `id`, `du`, `useradd`, `chpasswd`, `tar`, `find`, `df`, `date`.

## Instal·lació

```bash
git clone https://github.com/jeanda01013-tech/NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash.git
cd NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/scripts
chmod +x *.sh
```

## Instruccions d'ús

| Script | Ús | Codis de retorn |
|---|---|---|
| `check_root.sh` | `sudo ./check_root.sh` | 0 OK · 1 no és root |
| `check_space.sh` | `./check_space.sh <directori>` | 0 OK · 1 falta argument · 2 directori inexistent |
| `crea_usuari.sh` | `sudo ./crea_usuari.sh <usuari> <contrasenya>` | 0 creat · 1 no és root · 2 ús incorrecte · 3 ja existeix · 4 error de `useradd` |
| `alta_massiva.sh` | `sudo ./alta_massiva.sh usuaris.txt` | 0 OK · 1 no és root · 2 fitxer absent/inexistent |
| `backup_servidor.sh` | `sudo ./backup_servidor.sh /etc /var/backups` | 0 OK · 1 arguments · 2 origen inexistent · 3 no es pot crear el destí · 4 error de `tar` |
| `manteniment_sistema.sh` | `sudo ./manteniment_sistema.sh` | 0 OK · 1 no és root |

### Format del fitxer per a l'alta massiva

Una línia per usuari, amb els camps separats per `:`. Les línies buides i les
que comencen per `#` s'ignoren.

```
anna:Anna2026!
bernat:Bernat2026!
```

### Programació del manteniment amb cron

```bash
sudo cp scripts/manteniment_sistema.sh /usr/local/bin/
sudo chmod 700 /usr/local/bin/manteniment_sistema.sh
sudo crontab -e
# Afegir la línia (cada diumenge a les 02:00):
0 2 * * 0 /usr/local/bin/manteniment_sistema.sh
```

Per consultar el registre: `sudo tail -f /var/log/manteniment_sox.log`

## Bones pràctiques aplicades

- Tots els scripts comencen amb el shebang `#!/bin/bash` i una capçalera amb
  descripció, autoria, data, ús i codis de retorn.
- Variables en minúscula i `snake_case` (`directori_origen`, `nom_backup`...).
- Variables sempre entre cometes (`"$1"`) per suportar rutes amb espais.
- Codis de retorn diferents per a cada tipus d'error, útils per a
  l'automatització i la monitorització.

## Documentació

La descripció detallada de cada script i les captures de les proves reals són a
[documentacio.md](documentacio.md).
