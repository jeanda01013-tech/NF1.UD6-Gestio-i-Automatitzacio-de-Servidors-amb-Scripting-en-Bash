# Documentació tècnica dels scripts

## Entorn de proves

| Element | Valor |
|---|---|
| Virtualització | Oracle VirtualBox 7.2 |
| Sistema operatiu | Ubuntu Server 24.04 LTS (servidor `nsl`) |
| Usuari sense privilegis | `user1` |
| Usuari administrador | `root` (via `sudo -i`) |
| Ubicació dels scripts | `/home/user1/everpia/scripts` |

Després de cada execució es mostra el codi de retorn amb:

```bash
echo "Codi de retorn: $?"
```

## Bloc 1: Control de flux i validació

### Exercici 1.1 · `check_root.sh`

Comprova si l'execució té privilegis de superusuari:

- Sense privilegis: mostra un error i acaba amb codi `1`.
- Com a `root`: mostra l'usuari i el directori actual i acaba amb codi `0`.

La comprovació es fa amb `$(id -u)`: l'UID ha de ser `0` perquè sigui root.

**Prova sense privilegis (`user1`)**

![check_root.sh sense privilegis](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/01_check_root_no_root.png)

**Prova com a `root`**

![check_root.sh com a root](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/04_check_root_root.png)

### Exercici 1.2 · `check_space.sh`

Comprova els arguments i calcula la mida d'un directori:

- Sense argument: codi `1`.
- Directori inexistent: codi `2`.
- Directori existent: calcula la mida amb `du -sh` i acaba amb codi `0`.

La mida es mostra en format llegible (K, M o G), tot i que el missatge manté la paraula `bytes` perquè ho exigeix l'enunciat.

**Prova dels tres casos**

![check_space.sh](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/02_check_space.png)

## Bloc 2: Gestió d'usuaris i grups

### Exercici 2.1 · `crea_usuari.sh`

Crea un usuari amb directori personal, shell Bash i contrasenya.

| Validació | Acció o resultat |
|---|---|
| És root? | Si no, codi `1` |
| Hi ha 2 arguments? | Si no, mostra l'ús i codi `2` |
| L'usuari existeix? | Si existeix, codi `3` |
| Crear usuari | `useradd -m -s /bin/bash`; si falla, codi `4` |
| Assignar contrasenya | `echo "usuari:contrasenya" \| chpasswd` |

**Prova sense privilegis**

![crea_usuari.sh i alta_massiva.sh sense root](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/03_crea_usuari_no_root.png)

**Prova com a `root`**

S'ha creat l'usuari `joan` amb `/home/joan` i `/bin/bash`. Un segon intent mostra que l'usuari ja existeix i acaba amb codi `3`.

![crea_usuari.sh com a root](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/05_crea_usuari.png)

### Exercici 2.2 · `alta_massiva.sh`

Crea diversos usuaris a partir d'un fitxer amb el format `usuari:contrasenya`.

- Comprova que s'executa com a root i que el fitxer existeix.
- Llegeix el fitxer línia per línia.
- Ignora línies buides i comentaris.
- Comprova si cada usuari ja existeix.
- Crea els usuaris nous amb `useradd` i `chpasswd`.
- Finalment, mostra el total processat i el nombre de creats, existents i errors.

També elimina retorns de carro de fitxers de Windows i processa l'última línia si no acaba amb salt de línia.

**Primera execució**

Amb el fitxer `usuaris.txt` correcte es creen els quatre usuaris nous. Si el fitxer no existeix, l'script acaba amb codi `2`.

![alta_massiva.sh primera execució](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/06_alta_massiva.png)

**Segona execució**

Tots els usuaris apareixen com a existents i no es duen a terme duplicats.

![alta_massiva.sh segona execució](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/07_alta_massiva_repetida.png)

## Bloc 3: Automatització d'accions i manteniment

### Exercici 3.1 · `backup_servidor.sh`

Crea còpies de seguretat sense sobreescriure les anteriors.

- Valida dos arguments i que l'origen sigui un directori.
- Crea el directori de destinació si no existeix.
- Genera un nom amb data i hora, per exemple `backup_20261218_175905.tar.gz`.
- Comprimeix amb `tar -czf` i conserva rutes relatives.
- Si el procés falla, elimina l'arxiu incomplet i acaba amb codi `4`.

**Errors de validació**

![backup_servidor.sh errors](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/08_backup_errors.png)

**Còpia correcta de `/etc`**

L'script crea `/var/backups/client01` i genera un arxiu `tar.gz` amb el contingut de `/etc`.

![backup_servidor.sh còpia correcta](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/09_backup_ok.png)

Per restaurar la còpia:

```bash
tar -xzf backup_20261218_175905.tar.gz -C /ruta/restauracio
```

### Exercici 3.2 · `manteniment_sistema.sh`

Automatitza la neteja de temporals i el control d'espai del disc.

**Funcionament**

- Escriu les accions i els resultats a `/var/log/manteniment_sox.log` amb data i hora.
- Elimina fitxers de `/tmp` anteriors a 7 dies amb `find /tmp -type f -mtime +7 -delete`.
- Comprova l'ús del disc arrel.
- Si supera el 80 %, registra una alerta; si no, registra informació.

**Prova de neteja i registre**

Amb `prova_antiga.txt` i `prova_nova.txt`:

- S'elimina el fitxer antic.
- Es conserva el fitxer nou.
- El disc queda per sota del 80 % i el registre mostra `[INFO]`.

![manteniment_sistema.sh](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/10_manteniment.png)

**Programació amb cron**

L'script s'ha copiat a `/usr/local/bin/manteniment_sistema.sh` amb permisos `700`. La tasca s'executarà cada diumenge a les 02:00:

```bash
0 2 * * 0 /usr/local/bin/manteniment_sistema.sh
```

| Camp | Valor | Significat |
|---|---|---|
| Minut | `0` | minut 0 |
| Hora | `2` | les 02:00 |
| Dia del mes | `*` | qualsevol |
| Mes | `*` | qualsevol |
| Dia de la setmana | `0` | diumenge |

![Programació amb cron](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/11_cron.png)


