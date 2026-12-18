# NF1.UD6 · Gestió i Automatització de Servidors amb Scripting en Bash

## Descripció

Aquest projecte conté scripts en Bash per automatitzar tasques habituals d'administració de servidors: comprovacions, creació d'usuaris, còpies de seguretat i manteniment del sistema.

L'activitat té dues fases:

1. **Aprenentatge:** control de flux i gestió d'usuaris.
2. **Casos reals:** còpies de seguretat, neteja, control d'espai i tasques amb `cron`.

**Resultat d'aprenentatge:** RA5 · CA 5.5 – Executa operacions per automatitzar tasques del sistema.

## Estructura del repositori

```
.
├── README.md                  ← aquest fitxer
├── documentacio.md            ← descripció dels scripts i proves reals
├── IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/
│   └── 01…11_*.png            ← captures de la VM Ubuntu Server 24.04
└── scripts/
    ├── check_root.sh          ← Ex. 1.1  Comprovació de superusuari
    ├── check_space.sh         ← Ex. 1.2  Validació i espai ocupat
    ├── crea_usuari.sh         ← Ex. 2.1  Creació d'un usuari
    ├── alta_massiva.sh        ← Ex. 2.2  Alta massiva d'usuaris
    ├── usuaris.txt            ← Exemple per a l'alta massiva
    ├── backup_servidor.sh     ← Ex. 3.1  Còpia de seguretat
    └── manteniment_sistema.sh ← Ex. 3.2  Manteniment i cron
```

## Requisits

- GNU/Linux amb `bash`.
- Entorn provat amb Ubuntu Server 24.04 LTS i VirtualBox.
- Es necessiten privilegis de `root` o `sudo` en els scripts que gestionen usuaris, registres o directoris del sistema.
- Comandes principals: `id`, `du`, `useradd`, `chpasswd`, `tar`, `find`, `df` i `date`.

## Instal·lació

```bash
git clone https://github.com/jeanda01013-tech/NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash.git
cd NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/scripts
chmod +x *.sh
```

## Ús dels scripts

| Script | Ús | Codis de retorn |
|---|---|---|
| `check_root.sh` | `sudo ./check_root.sh` | `0` OK · `1` no és root |
| `check_space.sh` | `./check_space.sh <directori>` | `0` OK · `1` falta argument · `2` directori inexistent |
| `crea_usuari.sh` | `sudo ./crea_usuari.sh <usuari> <contrasenya>` | `0` creat · `1` no és root · `2` ús incorrecte · `3` ja existeix · `4` error |
| `alta_massiva.sh` | `sudo ./alta_massiva.sh usuaris.txt` | `0` OK · `1` no és root · `2` fitxer absent |
| `backup_servidor.sh` | `sudo ./backup_servidor.sh /etc /var/backups` | `0` OK · `1` arguments · `2` origen inexistent · `3` no es pot crear el destí · `4` error de `tar` |
| `manteniment_sistema.sh` | `sudo ./manteniment_sistema.sh` | `0` OK · `1` no és root |

## Alta massiva d'usuaris

Cada línia ha de tenir el format `usuari:contrasenya`. Les línies buides i les línies que comencen per `#` s'ignoren.

```
anna:Anna2026!
bernat:Bernat2026!
```

## Programació del manteniment

```bash
sudo cp scripts/manteniment_sistema.sh /usr/local/bin/
sudo chmod 700 /usr/local/bin/manteniment_sistema.sh
sudo crontab -e
```

Afegeix aquesta línia per executar el manteniment cada diumenge a les 02:00:

```bash
0 2 * * 0 /usr/local/bin/manteniment_sistema.sh
```

Per consultar el registre:

```bash
sudo tail -f /var/log/manteniment_sox.log
```

