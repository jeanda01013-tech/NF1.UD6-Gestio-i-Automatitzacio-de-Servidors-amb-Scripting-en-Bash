# Documentació tècnica dels scripts

**EverPia Consulting** · NF1.UD6 · Autoria: [Nom de l'alumne] · Data: 2026-12-18

Aquest document descriu el funcionament de cada script i mostra proves reals de
la seva execució.

## Entorn de proves

| Element | Valor |
|---|---|
| Virtualització | Oracle VirtualBox 7.2 |
| Sistema operatiu | Ubuntu Server 24.04 LTS (servidor `nsl`) |
| Usuari sense privilegis | `user1` |
| Usuari administrador | `root` (via `sudo -i`) |
| Ubicació dels scripts | `/home/user1/everpia/scripts` |

Totes les captures són de la consola de la màquina virtual. Després de cada
execució es mostra el codi de retorn amb `echo "Codi de retorn: $?"`.

---

## Bloc 1: Control de flux i validació

### Exercici 1.1 · `check_root.sh`

**Objectiu:** comprovar que l'script s'executa amb privilegis de superusuari.

**Funcionament:**

1. Obté l'UID de l'usuari amb `$(id -u)`.
2. Si l'UID és diferent de 0, mostra un error i surt amb codi `1`.
3. Si és root, mostra l'usuari actual (`whoami`) i el directori de treball
   (`$PWD`) i surt amb codi `0`.

```bash
uid_actual=$(id -u)
if [ "$uid_actual" -ne 0 ]; then
    echo "Error: Aquest script requereix privilegis de superusuari."
    exit 1
fi
```

**Prova 1 – executat com a usuari normal (`user1`):** l'script s'atura amb codi 1.

![check_root.sh sense privilegis](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/01_check_root_no_root.png)

**Prova 2 – executat com a `root`:** mostra l'usuari i el directori, codi 0.

![check_root.sh com a root](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/04_check_root_root.png)

---

### Exercici 1.2 · `check_space.sh`

**Objectiu:** validar el paràmetre d'entrada i calcular l'espai que ocupa un
directori.

**Funcionament:**

1. Si `$#` és 0 (cap argument) → error i codi `1`.
2. Si l'argument no és un directori existent (`-d`) → error i codi `2`.
3. Calcula la mida amb `du -sh` i n'extreu només el primer camp amb `cut -f1`.

```bash
espai=$(du -sh "$directori" 2>/dev/null | cut -f1)
echo "L'espai ocupat pel directori $directori és de $espai bytes."
```

**Prova – els tres casos:** sense argument (codi 1), directori inexistent
(codi 2) i directori correcte `/usr/share/doc`, que ocupa 34M (codi 0).

![check_space.sh](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/02_check_space.png)

> **Nota:** `du -sh` mostra la mida en format llegible (K, M, G). El missatge
> manté la paraula "bytes" tal com demana l'enunciat.

---

## Bloc 2: Gestió d'usuaris i grups

### Exercici 2.1 · `crea_usuari.sh`

**Objectiu:** crear un usuari amb directori personal, shell Bash i contrasenya,
amb totes les validacions prèvies.

| Pas | Comprovació | Si falla |
|---|---|---|
| 1 | És root? (`id -u`) | codi `1` |
| 2 | Exactament 2 arguments (`$# -ne 2`) | missatge d'ús, codi `2` |
| 3 | L'usuari ja existeix? (`id "$1" &>/dev/null`) | codi `3` |
| 4 | `useradd -m -s /bin/bash` | codi `4` |
| 5 | Assigna la contrasenya amb `echo "$1:$2" \| chpasswd` | — |

`&>/dev/null` redirigeix tant la sortida estàndard com la d'errors, de manera
que només ens interessa el codi de retorn de `id`.

**Prova 1 – sense privilegis:** tant `crea_usuari.sh` com `alta_massiva.sh`
s'aturen amb codi 1.

![crea_usuari.sh i alta_massiva.sh sense root](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/03_crea_usuari_no_root.png)

**Prova 2 – com a root:**

- amb un sol argument → missatge d'ús i codi 2;
- amb usuari i contrasenya → `Usuari joan creat correctament.` i codi 0;
- tornant-lo a crear → `L'usuari joan ja existeix al sistema.` i codi 3.

A `/etc/passwd` es veu que `joan` té el directori `/home/joan` i la shell
`/bin/bash`, i que el directori personal s'ha creat.

![crea_usuari.sh com a root](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/05_crea_usuari.png)

---

### Exercici 2.2 · `alta_massiva.sh`

**Objectiu:** crear molts usuaris de cop a partir d'un fitxer `usuari:contrasenya`.

**Funcionament:**

1. Comprova privilegis de root i que el fitxer existeixi (`-f`).
2. La funció `processar_usuari` rep nom i contrasenya, comprova si l'usuari
   existeix i, si no, el crea amb `useradd` i `chpasswd`.
3. Un bucle `while IFS=':' read -r nom_usuari contrasenya` llegeix el fitxer
   línia per línia i separa els dos camps pel caràcter `:`.
4. En acabar, mostra un resum amb el total de línies processades, usuaris
   creats, ja existents i errors.

Millores afegides: ignora línies buides i comentaris (`#`), elimina el retorn de
carro dels fitxers editats a Windows i processa l'última línia encara que no
acabi amb salt de línia.

```bash
while IFS=':' read -r nom_usuari contrasenya || [ -n "$nom_usuari" ]; do
    ...
    total_linies=$((total_linies + 1))
    processar_usuari "$nom_usuari" "$contrasenya"
done < "$fitxer_usuaris"
```

**Prova 1 – fitxer inexistent i primera alta:** es mostra el fitxer
`usuaris.txt`. Amb un fitxer que no existeix surt amb codi 2. Amb el fitxer
correcte es creen els 4 usuaris (la línia de comentari s'ignora).

![alta_massiva.sh primera execució](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/06_alta_massiva.png)

**Prova 2 – segona execució amb el mateix fitxer:** no es duplica cap usuari.
Tots apareixen com a ja existents, i a `/etc/passwd` es veuen els 5 usuaris
creats (`joan` de l'exercici 2.1 i els 4 del fitxer), amb UID del 1001 al 1005.

![alta_massiva.sh segona execució](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/07_alta_massiva_repetida.png)

---

## Bloc 3: Automatització d'accions i manteniment

### Exercici 3.1 · `backup_servidor.sh`

**Petició del client:** *"Necessitem una còpia de la configuració del
servidor (`/etc`) que no sobreescrigui les anteriors."*

**Funcionament:**

1. Valida que hi hagi 2 arguments i que l'origen sigui un directori existent.
2. Si el destí no existeix, el crea amb `mkdir -p`.
3. Genera el nom de l'arxiu amb la data i hora:
   ```bash
   data=$(date +%Y%m%d_%H%M%S)
   nom_backup="backup_${data}.tar.gz"
   ```
4. Comprimeix l'origen amb `tar -czf`. Amb `-C` es desa la ruta relativa
   (`etc/...`) i no l'absoluta, cosa que facilita la restauració.
5. Mostra la ruta i la mida de la còpia; si `tar` falla, esborra l'arxiu
   incomplet i surt amb codi `4`.

**Prova 1 – errors de validació:** amb un sol argument es mostra el missatge
d'ús (codi 1). Amb un origen inexistent surt amb codi 2.

![backup_servidor.sh errors](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/08_backup_errors.png)

**Prova 2 – còpia de `/etc`:** el destí `/var/backups/client01` no existia i
l'script el crea. Es genera `backup_20261218_175905.tar.gz` (572K) i
`tar -tzf` confirma que el contingut es desa amb rutes relatives (`etc/...`).

![backup_servidor.sh còpia correcta](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/09_backup_ok.png)

**Restauració:** `tar -xzf backup_20261218_175905.tar.gz -C /ruta/restauracio`

---

### Exercici 3.2 · `manteniment_sistema.sh`

**Petició del client:** *"El servidor es queda sense espai i ningú se n'adona
fins que falla. Volem neteja automàtica i avisos."*

**Funcionament:**

1. **Registre:** la funció `escriure_log` afegeix (`>>`) cada línia a
   `/var/log/manteniment_sox.log` precedida de `date '+%Y-%m-%d %H:%M:%S'`.
   L'script no mostra res per pantalla, cosa ideal per a cron.
2. **Neteja de temporals:** compta i esborra els fitxers de `/tmp` amb més de
   7 dies: `find /tmp -type f -mtime +7 -delete`.
3. **Control d'espai:** obté el percentatge d'ús de `/` amb
   `df --output=pcent /` i, si supera el 80 %, escriu una línia d'alerta.
4. **Planificació:** al final de l'script hi ha, comentada, la línia per al
   crontab de root.

```bash
us_disc=$(df --output=pcent / | tail -n 1 | tr -dc '0-9')
if [ "$us_disc" -gt "$llindar_disc" ]; then
    escriure_log "[ALERTA] Espai en disc ocupat per sobre del ${llindar_disc}% (Ús actual: ${us_disc}%)"
fi
```

**Prova – neteja i log:** per comprovar la neteja es creen dos fitxers a
`/tmp`: `prova_antiga.txt`, amb una data de fa 10 dies (`touch -d`), i
`prova_nova.txt`, d'avui.

Després d'executar l'script:

- `prova_antiga.txt` s'ha esborrat i `prova_nova.txt` s'ha mantingut.
- L'ús del disc és del 42 % (també es veu a `df -h /`), per sota del 80 %, i el
  log ho registra com a `[INFO]`. Si el disc superés el 80 %, la línia seria
  `[ALERTA] Espai en disc ocupat per sobre del 80% (Ús actual: X%)`.
- Totes les línies del log comencen amb la data i l'hora.

![manteniment_sistema.sh](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/10_manteniment.png)

**Planificació amb cron:** l'script es copia a `/usr/local/bin` amb permisos
`700` (només root) i s'afegeix la línia al crontab de root. `crontab -l`
confirma que ha quedat programat.

```
0 2 * * 0 /usr/local/bin/manteniment_sistema.sh
```

| Camp | Valor | Significat |
|---|---|---|
| minut | `0` | al minut 0 |
| hora | `2` | a les 02 h |
| dia del mes | `*` | qualsevol |
| mes | `*` | qualsevol |
| dia de la setmana | `0` | diumenge |

![Programació amb cron](IMG_NF1.UD6-Gestio-i-Automatitzacio-de-Servidors-amb-Scripting-en-Bash/11_cron.png)

---

## Resum de proves

| Script | Prova | Resultat esperat | Resultat obtingut |
|---|---|---|---|
| `check_root.sh` | Usuari normal | Error, codi 1 | ✅ |
| `check_root.sh` | Root | Usuari + `$PWD`, codi 0 | ✅ |
| `check_space.sh` | Sense argument | Error, codi 1 | ✅ |
| `check_space.sh` | Directori inexistent | Error, codi 2 | ✅ |
| `check_space.sh` | `/usr/share/doc` | Mida (34M), codi 0 | ✅ |
| `crea_usuari.sh` | Sense root | Error, codi 1 | ✅ |
| `crea_usuari.sh` | 1 argument | Missatge d'ús, codi 2 | ✅ |
| `crea_usuari.sh` | Usuari nou | Creat, codi 0 | ✅ |
| `crea_usuari.sh` | Usuari existent | Avís, codi 3 | ✅ |
| `alta_massiva.sh` | Sense root | Error, codi 1 | ✅ |
| `alta_massiva.sh` | Fitxer inexistent | Error, codi 2 | ✅ |
| `alta_massiva.sh` | Primera execució | 4 usuaris creats | ✅ |
| `alta_massiva.sh` | Segona execució | 4 ja existents, cap duplicat | ✅ |
| `backup_servidor.sh` | 1 argument | Missatge d'ús, codi 1 | ✅ |
| `backup_servidor.sh` | Origen inexistent | Error, codi 2 | ✅ |
| `backup_servidor.sh` | `/etc` → destí nou | Destí creat + `.tar.gz` amb data | ✅ |
| `manteniment_sistema.sh` | Fitxer de 10 dies a `/tmp` | Esborrat | ✅ |
| `manteniment_sistema.sh` | Log | Línies amb data i hora | ✅ |
| `manteniment_sistema.sh` | Crontab de root | Diumenge a les 02:00 | ✅ |

## Conclusions

- Els scripts substitueixen tasques manuals repetitives i eliminen errors humans.
- Les validacions i els codis de retorn fan que els scripts siguin segurs i
  fàcils d'integrar amb altres eines de monitorització.
- La combinació de logs amb data i `cron` permet un manteniment desatès i
  auditable per als clients d'EverPia Consulting.
