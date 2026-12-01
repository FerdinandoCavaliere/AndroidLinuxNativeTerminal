# Guida 4 – JetBrains DataGrip

Prerequisiti: [Guida 1](./01-terminale-android-xfce.md) (XFCE, sezione 7b per l'estrazione degli archivi) e, per l'impostazione dei lanciatori, la [Guida 3](./03-rider.md).

DataGrip non usa .NET: non servono `DOTNET_ROOT` e `PATH`. Versione usata: 2026.3, per **aarch64**.

## 1. Download e verifica

Scarica da `jetbrains.com/datagrip/download` la versione Linux **ARM64 (aarch64)** `.tar.gz`, non quella x86-64. Firefox la salva in `~/Downloads` (circa 1,2 GB).

```
ls -l ~/Downloads
gzip -t ~/Downloads/datagrip-2026.3-aarch64.tar.gz && echo OK
```

`gzip -t` deve stampare `OK`.

## 2. Estrazione

Da riga di comando (sempre valida):

```
mkdir -p ~/opt && tar -xzf ~/Downloads/datagrip-2026.3-aarch64.tar.gz -C ~/opt
mv ~/opt/DataGrip-2026.3 ~/opt/datagrip
ls ~/opt/datagrip/bin
```

In `bin` ci sono `datagrip` e le icone `datagrip.svg` e `datagrip.png`.

Con il tasto destro in Thunar ("Estrai qui") funziona solo dopo aver spostato la cartella temporanea di Xarchiver su disco: vedi Guida 1, sezione 7b. In caso contrario `/tmp` (in RAM, 2,4 GB) si riempie.

Dopo aver verificato che tutto funziona puoi cancellare l'archivio: `rm ~/Downloads/datagrip-2026.3-aarch64.tar.gz`.

## 3. Lanciatore nel menu di XFCE

> **Stato: verificato sul tablet.** DataGrip parte dal menu.

```
nano ~/.local/share/applications/datagrip.desktop
```

Contenuto:

```
[Desktop Entry]
Type=Application
Name=JetBrains DataGrip
Comment=IDE per database
Exec=/home/droid/opt/datagrip/bin/datagrip
Icon=/home/droid/opt/datagrip/bin/datagrip.svg
Terminal=false
Categories=Development;IDE;Database;
StartupNotify=true
StartupWMClass=jetbrains-datagrip
```

Poi:

```
chmod +x ~/.local/share/applications/datagrip.desktop
```

Si trova in `Applications > Development`. I percorsi nei `.desktop` sono assoluti (`~` non si espande).

## 4. Finestra che sparisce: forzare X11 (`XToolkit`)

> **Stato: verificato sul tablet** (DataGrip 2026.3).

Come per Rider (vedi [Guida 3](./03-rider.md), sezione 4c), DataGrip usa il toolkit Wayland nativo (`WLToolkit`) e dentro XFCE la sua finestra sparisce se clicchi altrove o la minimizzi.

> **Serve solo dentro XFCE.** Se avvii DataGrip senza XFCE, da un terminale normale dell'app Terminale (solo Weston), la correzione non serve. **Non verificato** per DataGrip: per Rider è stato provato e funziona (Guida 3, sezione 4c), e DataGrip ha la stessa base Java. Se lo provi senza XFCE e la riga `XToolkit` è già nelle opzioni, e qualcosa non va, togli la riga.

Con DataGrip chiuso, aggiungi in fondo a `~/opt/datagrip/bin/datagrip64.vmoptions`, **su una riga nuova**:

```
-Dawt.toolkit.name=XToolkit
```

Riapri DataGrip dal menu: ora è una finestra normale (minimizza, pannello, `Alt` + `Tab`).

Se sostituisci la cartella per aggiornare DataGrip, il file `datagrip64.vmoptions` si cancella: rimetti la riga.

## Non fatto

- Connessione a un database e prova dei driver.
- Limiti di memoria: `datagrip64.vmoptions` ha già `-Xmx750m` (valore delle opzioni predefinite 2026.3). Con 6 GB alla VM e Rider e DataGrip insieme non è stato notato nessun problema; se compaiono, ricontrolla con `free -h` e `swapon --show`.
