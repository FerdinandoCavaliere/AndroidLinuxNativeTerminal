# Guida 3 – JetBrains Rider

Prerequisiti: [Guida 1](./01-terminale-android-xfce.md) (XFCE funzionante) e [Guida 2](./02-dotnet-vscode.md) (.NET SDK in `~/.dotnet`).

L'app Terminale di Android esegue una vera VM Debian, non un ambiente emulato: Rider gira in modo fluido, con 6 GB di RAM assegnati alla VM (all'inizio erano 4 GB).

## Indice

1. [Download e verifica](#1-download-e-verifica)
2. [Estrazione](#2-estrazione)
3. [Avvio](#3-avvio)
4. [Configurazione](#4-configurazione)
5. [Problemi incontrati](#5-problemi-incontrati)

---

## 1. Download e verifica

La versione usata è la 2026.2.4.1 per aarch64. Per un'altra versione cambia il numero nell'indirizzo.

```
mkdir -p ~/opt
cd ~/opt
wget https://download.jetbrains.com/rider/JetBrains.Rider-2026.2.4.1-aarch64.tar.gz
```

Il file pesa circa **2,2 GB** (2388552331 byte). La dimensione è un controllo utile, ma non basta.

**Verifica sempre l'integrità prima di estrarre:**

```
ls -l JetBrains.Rider-2026.2.4.1-aarch64.tar.gz
md5sum JetBrains.Rider-2026.2.4.1-aarch64.tar.gz
gzip -t JetBrains.Rider-2026.2.4.1-aarch64.tar.gz && echo OK
```

L'MD5 corretto per questa versione è `37cf8fbcf95b72d2c8e429a6072dc0fc`. Corrisponde all'ETag che il server restituisce con:

```
wget --spider -S https://download.jetbrains.com/rider/JetBrains.Rider-2026.2.4.1-aarch64.tar.gz 2>&1 | grep -i etag
```

Per una versione diversa, usa l'ETag che il server restituisce con quel comando.

`gzip -t` deve stampare `OK`.

> `wget -c` risponde "The file is already fully retrieved" anche a un file corrotto, se ha già la dimensione giusta. In quel caso cancellalo e riscaricalo da zero.

## 2. Estrazione

```
tar -xzf JetBrains.Rider-2026.2.4.1-aarch64.tar.gz
ls
```

Compare una cartella con un nome tipo `JetBrains Rider-2026.2.4.1`. Rinominala e libera spazio, solo se `tar` non ha dato errori:

```
mv JetBrains\ Rider-* rider
rm JetBrains.Rider-2026.2.4.1-aarch64.tar.gz
ls rider/bin
```

Deve esserci `rider`, e anche `rider.sh`.

Se avevi un'estrazione parziale da un file corrotto, cancellala prima: `rm -rf ~/opt/JetBrains*Rider*/` (lo slash finale limita il comando alle cartelle) oppure `rm -rf ~/opt/rider`. Controlla il nome con `ls`.

## 3. Avvio

Rider è un'app grafica, quindi si avvia dentro XFCE.

1. Avvia XFCE (Guida 1, sezione 5: xterm, schermo intero, `~/start-xfce.sh`).
2. Apri `xfce4-terminal` e lancia:
   ```
   ~/opt/rider/bin/rider
   ```
   Il primo avvio è lento (anche un minuto). Lanciando `rider.sh` compare un avviso che consiglia di usare `rider`: funzionano entrambi.

Si apre anche senza XFCE, solo con Weston: da xterm, `DISPLAY=:0 ~/opt/rider/bin/rider`.

**Lancialo da un terminale di XFCE**, non dal menu: il menu non carica `~/.bashrc`, e Rider potrebbe non trovare `DOTNET_ROOT` e `PATH` di .NET.

Alias comodo:

```
echo "alias rider='~/opt/rider/bin/rider'" >> ~/.bashrc
source ~/.bashrc
```

## 4. Configurazione

**SDK .NET.** Rider ha trovato da solo l'SDK installato in `~/.dotnet` ed è riuscito a compilare una console app. Si controlla in `Settings > Build, Execution, Deployment > Toolset and Build`.

**Memoria.** Con 6 GB di RAM alla VM (all'inizio 4 GB), se la macchina rallenta limita Rider. Nelle opzioni predefinite della 2026.3 c'è già `-Xmx2048m`. Il limite vale solo per la parte Java: Rider ha anche un processo .NET separato (`Rider.Backend`) che non è limitato da `-Xmx`. Non è stato verificato dove salvi i valori `Help > Change Memory Settings` (di solito in un file utente).

```
nano ~/opt/rider/bin/rider64.vmoptions
```
e aggiungi o modifica la riga:
```
-Xmx1536m
```
Riavvia Rider. Se vedi lo swap salire o la VM bloccarsi, abbassa il valore. Controlla l'uso della RAM con `free -h`. Chiudi VS Code e Firefox, se non ti servono.

**Dimensione dell'interfaccia.** In modalità "metà" (1480x924) con DPI 110 è leggibile. Se è troppo piccola, due strade che non abbiamo verificato su questa VM:
- in `rider64.vmoptions` aggiungi `-Dsun.java2d.uiScale=1.25` (o `1.5`);
- oppure alza il DPI di XFCE (Guida 1, sezione 6).

**Prova.**
```
dotnet new console -o ~/prova
```
Apri la cartella `~/prova` da Rider e compila.

## 4b. Lanciatore nel menu di XFCE (file `.desktop`)

> **Stato: verificato sul tablet.** La voce compare nel menu e Rider si avvia dal lanciatore.

Nella stessa cartella Rider crea da solo `jetbrainsd.desktop` (gestore dei link `jetbrains://`): è normale, non toccarlo. La cartella `Applications` che vedi nel file manager può essere quella di sistema (`/usr/share/applications`, serve `sudo`): il nostro file va invece in `~/.local/share/applications`.

Il menu di XFCE non carica `~/.bashrc`, quindi `DOTNET_ROOT` e `PATH` vanno impostati nel comando con `env`.

Controlla prima il nome dell'icona:

```
ls ~/opt/rider/bin/*.svg ~/opt/rider/bin/*.png
```

Crea il file:

```
mkdir -p ~/.local/share/applications
nano ~/.local/share/applications/rider.desktop
```

Contenuto:

```
[Desktop Entry]
Type=Application
Name=JetBrains Rider
Comment=IDE per .NET
Exec=env DOTNET_ROOT=/home/droid/.dotnet PATH=/usr/local/bin:/usr/bin:/bin:/home/droid/.dotnet /home/droid/opt/rider/bin/rider
Icon=/home/droid/opt/rider/bin/rider.svg
Terminal=false
Categories=Development;IDE;
StartupNotify=true
StartupWMClass=jetbrains-rider
```

Note:
- Nei file `.desktop` non si espandono `~` e `$HOME`: i percorsi sono assoluti (`/home/droid/...`).
- Se l'icona non è `rider.svg`, correggi la riga `Icon=` con il file trovato dal comando `ls`.
- Dopo il salvataggio: `chmod +x ~/.local/share/applications/rider.desktop`. Il lanciatore compare in `Applications > Development`, a volte dopo un nuovo login.

## 4c. Finestra che sparisce: forzare X11 (`XToolkit`)

> **Stato: verificato sul tablet** (Rider 2026.3). La tastiera con il layout `itfix` (Guida 1, sezione 6) continua a funzionare anche con X11.

#### Sintomo

Dentro XFCE la finestra di Rider sparisce appena clicchi su un'altra finestra o la minimizzi. Non compare nel pannello, né con `Alt` + `Tab`, e `DISPLAY=:5 wmctrl -l` non la elenca. Se la finestra è sparita, il menu non riapre Rider, perché il processo è ancora attivo: chiudilo con `kill $(pgrep -o -f "opt/rider/bin/rider")`.

#### Causa

Il log (`grep -i -m5 -E "toolkit|wayland" ~/.cache/JetBrains/Rider*/log/idea.log`) mostra:

```
toolkit: sun.awt.wl.WLToolkit
```

Cioè Rider usa **Wayland nativo** e parla direttamente con Weston, saltando XFCE (che gira su Xwayland `:5`). La sua finestra non è gestita da `xfwm4`, e finisce coperta dalla finestra a schermo intero di XFCE. Lanciato da un terminale normale, fuori da XFCE, funziona bene. DataGrip ha lo stesso comportamento (stessa base Java).

> **Serve solo dentro XFCE.** Questa correzione (e la riga `XToolkit`) riguarda il desktop XFCE. Se avvii le applicazioni **senza XFCE**, da un terminale normale dell'app Terminale (solo Weston), il problema non c'è. **Verificato**: Rider lanciato così **senza** la riga `XToolkit` nelle opzioni funziona; Rider e Mousepad lanciati con `&` nello stesso tab (`DISPLAY=:0 mousepad &`) restano entrambi visibili, e cliccando una finestra va in primo piano senza far sparire l'altra. Quindi la causa non è il tab ma XFCE a schermo intero, che copre le finestre su `:0`. Mousepad si apre e la tilde si scrive; `xev` su `:0` mostra che `AltGr` + `ì` arriva come `asciitilde`, quindi `itfix` funziona anche senza XFCE. **Non verificato**: DataGrip senza XFCE, e come si comporta Rider senza XFCE **con** la riga `XToolkit` già nelle opzioni. `itfix` e `weston.ini` servono in entrambi i casi (Guida 1, sezione 6). **Se alterni i due modi, ricorda di rimettere la riga `XToolkit` prima di usare XFCE.**
>
> **Il limite è il terminale normale di Android, non le applicazioni.** Il terminale dell'app Terminale usa la tastiera di Android e non passa da Weston: lì la tilde e `AltGr` + `\` non funzionano. Per scrivere un percorso senza `~` si usa `$HOME`, per esempio `$HOME/xev0.txt` o `/var/tmp/...`.

#### Soluzione

Con Rider chiuso, aggiungi in fondo a `~/opt/rider/bin/rider64.vmoptions`, **su una riga nuova**:

```
-Dawt.toolkit.name=XToolkit
```

Riapri Rider dal menu. Ora è una finestra normale di XFCE: si può minimizzare, compare nel pannello e funziona `Alt` + `Tab`.

Per controllare, nel log deve comparire un toolkit diverso da `WLToolkit`.

Note:
- Il file `rider64.vmoptions` in `bin` si cancella se sostituisci la cartella per un aggiornamento (vedi "Non fatto"): dopo ogni aggiornamento rimetti la riga, e anche `-Xmx` della sezione 4. Vale lo stesso per DataGrip (`datagrip64.vmoptions`).
- La prova `-Dcom.sun.awt.use.national.layouts=true` non serviva a nulla: non aggiungerla.

## 5. Problemi incontrati

| Sintomo | Causa | Soluzione |
|---|---|---|
| `curl`: *Segmentation fault* dopo 138 byte | Bug di `curl` in questa VM, sul redirect | Usa `wget` |
| `tar`: `invalid compressed data--format violated` / `Unexpected EOF` | Download corrotto, anche con la dimensione giusta | Confronta `md5sum`, cancella il file e riscarica da zero |
| `wget -c` dice "already fully retrieved" | Il file ha già la dimensione del server, ma può essere corrotto | Cancella e riscarica senza `-c` |
| Avviso "use rider instead of rider.sh" | `rider.sh` è lo script vecchio | Ignoralo, o lancia `rider` |
| Rider non trova .NET | `DOTNET_ROOT` e `PATH` non caricati | Lancialo dal terminale di XFCE, non dal menu |
| La finestra di Rider sparisce se clicchi altrove o la minimizzi | Toolkit Wayland nativo (`WLToolkit`), non gestito da `xfwm4` | `-Dawt.toolkit.name=XToolkit` in `rider64.vmoptions` (sezione 4c) |
| `AltGr` + `\` scrive `¬` e `¦` | Layout `it` standard in Weston | Layout `itfix` (Guida 1, sezione 6) |

## Non fatto

- Aggiornamento di Rider: non passa da `apt`. Scarica il nuovo archivio, verifica l'MD5, estrailo al posto di `~/opt/rider` oppure usa l'aggiornamento interno dell'IDE (non provato).
