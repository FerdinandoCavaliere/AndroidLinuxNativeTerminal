# Guida 6 – Backup e ripristino dell'ambiente

Prerequisiti: le Guide 1-5 (descrivono ogni componente). Questa guida spiega come **salvare** l'ambiente (il *backup*, cioè la creazione della cartella `kit`) e come **ricrearlo** su una VM nuova, per esempio dopo aver disattivato le opzioni sviluppatore, che cancellano la VM. Il ripristino si può fare con uno script oppure a mano.

## Indice

1. [Come funziona](#1-come-funziona)
2. [Il kit](#2-il-kit)
3. [Backup: creare e aggiornare il kit](#3-backup-creare-e-aggiornare-il-kit)
4. [Ripristino: preparazione (comune)](#4-ripristino-preparazione-comune)
5. [Ripristino con lo script](#5-ripristino-con-lo-script)
6. [Ripristino manuale (senza script)](#6-ripristino-manuale-senza-script)
7. [Verifica finale](#7-verifica-finale)
8. [Cosa NON è coperto](#8-cosa-non-è-coperto)
9. [Stato della verifica](#9-stato-della-verifica)

---

## 1. Come funziona

Sul tablet non si può copiare e incollare nel terminale, quindi tutto passa da **file**, non da comandi digitati:

```
Debian (VM)  --Thunar-->  /mnt/shared/Download/kit  -->  Google Drive  -->  PC
```

- **Il kit** è una cartella con i file di configurazione veri della VM e lo script `ripristina.sh`. Sta su Google Drive (e nella cartella del progetto sul PC).
- **Le guide** (questa serie) spiegano il perché e i comandi da ripetere a mano se qualcosa non va.
- Su una VM nuova si porta il kit sul tablet e si lancia **un solo comando corto**.

`/mnt/shared` dentro la VM è il file system di Android: `/mnt/shared/Download` è la cartella Download del tablet.

## 2. Il kit

Cartella `kit/`, con questi file. La colonna "Destinazione" dice dove li rimette `ripristina.sh`.

| File nel kit | Destinazione nella VM | Note |
|---|---|---|
| `ripristina.sh` | (si esegue dal kit) | Lo script di ripristino. Scritto sul PC, non esiste nella VM |
| `start-xfce.sh` | `~/start-xfce.sh` | Guida 1, sezione 4 (senza la riga `xkbcomp`, non più necessaria) |
| `xkb/symbols/itfix` | `~/.config/xkb/symbols/itfix` | Layout con `< >` (Guida 1, sezione 6) |
| `keyring.desktop` | `~/.config/autostart/` | Avvio del portachiavi (Guida 1, sezione 3b) |
| `xarchiverrc` | `~/.config/xarchiver/` | Cartella temporanea `/var/tmp` (Guida 1, sezione 7b) |
| `rider.desktop`, `datagrip.desktop` | `~/.local/share/applications/` | Lanciatori nel menu |
| `xfce4/` | `~/.config/xfce4/` | Pannelli e dock, tema, icone, font, cursore, trasparenze, sfondo (il percorso), scorciatoie, icone del desktop |
| `sfondi/` | `~/Pictures/` | Immagine dello sfondo (`debian-baby.jpg`) |

Il kit contiene anche file **di riferimento, non usati dallo script**:

| File | Perché c'è |
|---|---|
| `weston.ini` | Com'è il file ora. Lo script **non lo sostituisce**: cambia solo il layout nel `weston.ini` della VM nuova, perché il resto del file può dipendere dalla versione del Terminale Android |
| `weston.ini.bak` | Il file com'era prima di `itfix` (`keymap_layout=it`) |
| `.bashrc` | Com'è ora. Lo script **aggiunge** solo le righe nostre (`DOTNET_ROOT`, `PATH` e la correzione di `DISPLAY`) |
| `rider64.vmoptions`, `datagrip64.vmoptions` | Lo script non li copia (cambiano con la versione): aggiunge solo `-Dawt.toolkit.name=XToolkit` |
| `pacchetti.txt` | Elenco `apt-mark showmanual`. Include i pacchetti di base della VM, che non vanno reinstallati |
| `weston.env` | File vuoto trovato in `~/.config`. Non serve |
| `tastiera.xkb` | Mappa tastiera caricata in passato da `start-xfce.sh`. **Non serve più** (con `itfix` basta `weston.ini`) |

## 3. Backup: creare e aggiornare il kit

Il backup **è** la cartella `kit`. Si crea con Thunar, da XFCE, e si rifà ogni volta che cambi qualcosa di importante (un lanciatore, il pannello, un'opzione). Non serve fermare nulla: sono solo copie.

**Passo 1. Crea la cartella.** In Thunar premi `Ctrl+L`, scrivi `/mnt/shared/Download` e Invio. Tasto destro, `Create Folder`, nome `kit`. Se esiste già, la riusi e sovrascrivi i file (Thunar chiede conferma).

**Passo 2. Copia i file.** Apri la cartella di origine, premi `Ctrl+H` per vedere i file nascosti (quelli che iniziano con il punto), seleziona e trascina (o `Ctrl+C` / `Ctrl+V`) dentro `kit`. **Tutto nella stessa cartella `kit`, senza sottocartelle**, tranne dove indicato:

| Elemento | Percorso nella VM |
|---|---|
| `.bashrc` | `/home/droid/.bashrc` |
| `start-xfce.sh` | `/home/droid/` |
| `weston.ini` | `/home/droid/.config/weston.ini` |
| cartella `xkb` (con dentro `symbols/itfix`) | `/home/droid/.config/xkb` |
| cartella `xfce4` | `/home/droid/.config/xfce4` |
| cartella `sfondi` (con dentro lo sfondo) | crea `sfondi` nel kit e copiaci l'immagine da `/home/droid/Pictures/` |
| `xarchiverrc` | `/home/droid/.config/xarchiver/xarchiverrc` |
| `keyring.desktop` | `/home/droid/.config/autostart/keyring.desktop` |
| `rider.desktop`, `datagrip.desktop` | `/home/droid/.local/share/applications/` |
| `rider64.vmoptions` | `/home/droid/opt/rider/bin/` |
| `datagrip64.vmoptions` | `/home/droid/opt/datagrip/bin/` |

Le due cartelle `xkb` e `xfce4` si copiano intere: devono restare cartelle dentro `kit`.

**Passo 3. L'elenco dei pacchetti.** Si fa dal terminale di XFCE:

```
apt-mark showmanual > /mnt/shared/Download/kit/pacchetti.txt
```

**Passo 4. Controlla il risultato.** `/mnt/shared/Download/kit` deve contenere questi elementi:

```
.bashrc  datagrip.desktop  datagrip64.vmoptions  keyring.desktop  pacchetti.txt
rider.desktop  rider64.vmoptions  start-xfce.sh  weston.ini  xarchiverrc
xfce4/  xkb/  sfondi/
```

Si controlla con `ls -A /mnt/shared/Download/kit` dal terminale. (Il file `weston.env`, i file `.bak` e `ripristina.sh` non vengono dalla VM.)

**Passo 5. Porta il kit fuori.** Dal tablet, con l'app File di Android, carica la cartella `kit` (da `Download`) su Google Drive. Poi da Drive scaricala sul PC, nella cartella del progetto.

**Sul PC si aggiungono a parte**: `ripristina.sh` (si modifica sul PC, non esiste nella VM) e le guide `.md`.

**Non fa parte del kit** ma va salvato a mano allo stesso modo: i tuoi **progetti e documenti** (cartella in `/mnt/shared/Download`, poi su Drive).

## 4. Ripristino: preparazione (comune)

I passi 1-3 valgono sia per lo script sia per il ripristino manuale.
1. **Riattiva il Terminale Linux** e crea la VM (Guida 1, sezione 1). Imposta la modalità dello schermo che ti serve (metà o full).
2. **Porta il kit sul tablet.** Scarica da Google Drive la cartella `kit` sul tablet. Se arriva come zip, estraila con l'app File di Android. Alla fine la cartella deve essere `Download/kit`, quindi `/mnt/shared/Download/kit` dentro la VM. Controlla dal terminale normale:
   ```
   ls /mnt/shared/Download/kit
   ```
   Deve elencare `ripristina.sh`, `start-xfce.sh`, `xfce4` e gli altri file.
3. **Scarica a mano gli archivi grandi**, nella cartella Download del tablet (o `~/Downloads` della VM). Lo script li trova da solo:

   | Cosa | Dove | Nome del file |
   |---|---|---|
   | Rider | `jetbrains.com/rider/download`, Linux **ARM64 (aarch64)** `.tar.gz` | `JetBrains.Rider-2026.3-aarch64.tar.gz` (o la versione attuale) |
   | DataGrip | `jetbrains.com/datagrip/download`, Linux **ARM64 (aarch64)** `.tar.gz` | `datagrip-2026.3-aarch64.tar.gz` (o la versione attuale) |
   | Cascadia Code | `github.com/microsoft/cascadia-code/releases` | `CascadiaCode-<versione>.zip` |
   | Google Chrome (facoltativo) | `google.com/chrome`, versione Linux **arm64** `.deb` | `google-chrome-stable_current_arm64.deb` |
   | ONLYOFFICE (facoltativo) | **Nessun download**: si installa dal repository ufficiale (Guida 5, sezione 5) | — |

   Gli indirizzi `download.jetbrains.com/rider/JetBrains.Rider-2026.3-aarch64.tar.gz` e `download.jetbrains.com/datagrip/datagrip-2026.3-aarch64.tar.gz` esistono (controllati con una richiesta `HEAD`, risposta 200). Per i file JetBrains verifica sempre l'integrità: lo script fa `gzip -t`, ma l'MD5/SHA256 sul sito è più sicuro (Guida 3, sezione 1).
## 5. Ripristino con lo script

Dopo la preparazione (sezione 4):

1. **Lancia lo script**, dal terminale normale dell'app Terminale:
   ```
   bash /mnt/shared/Download/kit/ripristina.sh
   ```
   (con `Tab` si completano i nomi). Chiede la password di `sudo` solo se serve. Durante l'installazione di VS Code compare la domanda sul repository Microsoft: rispondi **Sì**, la chiave la sistema lo script.
   Dura diversi minuti, soprattutto per `apt` e VS Code. Se un passo fallisce, l'errore resta a schermo e lo script **continua**: leggi l'output, risolvi e rilancia (i passi già fatti vengono saltati).
2. **Chiudi e riapri l'app Terminale.** Weston legge `weston.ini` (layout `itfix`) solo all'avvio.
3. **Avvia XFCE** con la procedura solita (Guida 1, sezione 5): `DISPLAY=:0 xterm &`, schermo intero, `~/start-xfce.sh`.
4. **Accedi agli account** in VS Code, Rider e DataGrip (sincronizzazione di impostazioni e plugin). Al primo uso il portachiavi chiede una password: **lasciala vuota** (Invio).

### Cosa fa `ripristina.sh`

Sette passi, in ordine. Ogni passo già fatto viene saltato, quindi si può rilanciare.

| Passo | Cosa fa | Guida |
|---|---|---|
| 1 | `apt update`, installa XFCE (senza pacchetti consigliati) e tutto il resto: `xterm mousepad wget gpg unzip gvfs firefox-esr thunar-archive-plugin xarchiver gnome-keyring libsecret-1-0 libxkbcommon-tools x11-utils wmctrl libicu-dev xfonts-base papirus-icon-theme arc-theme greybird-gtk-theme fonts-inter xfce4-whiskermenu-plugin bibata-cursor-theme`; poi imposta il fuso orario `Europe/Rome` | 1, 2b, 5 |
| 2 | Copia i file di configurazione del kit (compresa la cartella `xfce4`); copia lo sfondo da `sfondi` in `~/Pictures`; aggiunge le righe a `~/.bashrc`; cambia il layout in `~/.config/weston.ini` (e ne salva una copia in `weston.ini.orig`) | 1, 3b, 5, 6, 7b |
| 3 | Installa .NET SDK con `dotnet-install.sh` (`wget`) | 2 |
| 4 | Scarica e installa VS Code (`.deb` arm64 con `wget`), poi installa la chiave Microsoft del repository (scaricata in un file e convertita con `gpg --dearmor`) | 2 |
| 5 | Se trova l'archivio di Rider: controlla con `gzip -t`, estrae in `~/opt/rider`, aggiunge `-Dawt.toolkit.name=XToolkit` a `rider64.vmoptions` | 3 |
| 6 | Come il passo 5, per DataGrip (`~/opt/datagrip`) | 4 |
| 7 | Se trova lo zip di Cascadia Code: copia i `.ttf` di `ttf/static` in `~/.local/share/fonts` e fa `fc-cache -f` | 5 |
| Extra | Se trova `google-chrome-stable_current_arm64.deb`: lo installa con `apt` (facoltativo) | 5 |
| Extra | ONLYOFFICE (facoltativo): scarica la chiave del repository con `gpg` dal keyserver, aggiunge `/etc/apt/sources.list.d/onlyoffice.list` e installa con `apt`. Richiede la rete | 5 |

Note:
- Se gli archivi di Rider, DataGrip o del font non ci sono, lo script lo dice e prosegue: scaricali e **rilancia** lo script.
- Lo script usa `wget` e non `curl`, che su questa VM va in *segmentation fault*.
- Non tocca i progetti, né i token del portachiavi.

## 6. Ripristino manuale (senza script)

Ottiene lo stesso risultato dello script, un componente alla volta. Dopo la preparazione (sezione 4), i comandi si digitano nel **terminale normale** dell'app Terminale, fino all'avvio di XFCE. Ogni punto rimanda alla guida che spiega il motivo.

> **Stato: scritto a partire dalle guide e dallo script, mai eseguito su una VM nuova.**

> **Idea per non digitare tutto, verificata sul tablet (copia e incolla di `echo OK`).** Se porti sul tablet anche le guide `.md` (per esempio nella cartella `kit`), una volta in XFCE puoi aprirle con Mousepad e copiare i comandi nel terminale di XFCE (`Ctrl+C` nell'editor, `Ctrl+Shift+V` nel terminale). Funziona solo tra applicazioni *dentro* XFCE, non dalla chat né dal terminale normale dell'app. I primi passi, quelli che installano XFCE (passo 1), vanno digitati a mano o fatti con lo script.

**Passo 1. Pacchetti** (Guida 1, sezioni 2, 3, 3b, 7, 7b). Un comando per volta:

```
sudo apt update
```

```
sudo apt install -y --no-install-recommends xfce4 xfce4-terminal dbus-x11 xwayland x11-xserver-utils wayland-utils
```

```
sudo apt install -y xterm mousepad wget gpg unzip gvfs firefox-esr
```

`gvfs` serve per il **cestino**: senza, l'icona Trash non compare sul desktop e Thunar non sposta i file nel cestino (Guida 1, sezione 3). Con `--no-install-recommends` non verrebbe installato.

```
sudo apt install -y thunar-archive-plugin xarchiver gnome-keyring libsecret-1-0
```

```
sudo apt install -y libxkbcommon-tools x11-utils wmctrl libicu-dev xfonts-base
```

```
sudo apt install -y papirus-icon-theme arc-theme greybird-gtk-theme fonts-inter xfce4-whiskermenu-plugin bibata-cursor-theme
```

L'errore `Missing key EB3E94ADBE1229CF` su `apt update` riguarda solo il repository di VS Code (non ancora installato su una VM nuova): ignoralo.

**Passo 2. Fuso orario** (Guida 1, sezione 2b). La VM parte in UTC:

```
sudo timedatectl set-timezone Europe/Rome
```

**Passo 3. File di configurazione del kit.** Prima una scorciatoia per il percorso (vale solo in quel terminale; se lo chiudi, rifalla):

```
K=/mnt/shared/Download/kit
```

```
mkdir -p ~/.config/autostart ~/.config/xkb/symbols ~/.config/xarchiver ~/.config/xfce4 ~/.local/share/applications ~/opt
```

```
cp $K/start-xfce.sh ~/
chmod +x ~/start-xfce.sh
```

```
cp $K/xkb/symbols/itfix ~/.config/xkb/symbols/
cp $K/keyring.desktop ~/.config/autostart/
cp $K/xarchiverrc ~/.config/xarchiver/
```

```
cp $K/rider.desktop $K/datagrip.desktop ~/.local/share/applications/
chmod +x ~/.local/share/applications/rider.desktop ~/.local/share/applications/datagrip.desktop
```

```
cp -r $K/xfce4/. ~/.config/xfce4/
```

Lo sfondo (il file di configurazione di XFCE punta a `/home/droid/Pictures/debian-baby.jpg`):

```
mkdir -p ~/Pictures
cp $K/sfondi/* ~/Pictures/
```

(Il punto dopo `xfce4/` è importante: copia il *contenuto* della cartella.) Cosa sono questi file: Guida 1 sezioni 4, 3b, 6, 7b e Guida 3 sezione 4b.

**Passo 4. `~/.bashrc`** (Guida 2 sezione 1 e Guida 1 sezione 6). Non sostituirlo con quello del kit: aggiungi solo le nostre righe in fondo.

```
nano ~/.bashrc
```

Righe da aggiungere **in fondo**:

```
export DOTNET_ROOT=$HOME/.dotnet
export PATH=$PATH:$HOME/.dotnet

if [ "$XDG_SESSION_TYPE" = x11 ]; then
    export DISPLAY=:5 GDK_BACKEND=x11
fi
```

Salva con `Ctrl+O`, Invio, `Ctrl+X`.

**Passo 5. Layout della tastiera in Weston** (Guida 1, sezione 6). Prima una copia di sicurezza:

```
cp ~/.config/weston.ini ~/.config/weston.ini.orig
nano ~/.config/weston.ini
```

In fondo al file (dopo una riga vuota) aggiungi la sezione, **oppure**, se `[keyboard]` c'è già, cambia le due righe in questa forma:

```
[keyboard]
keymap_layout=itfix
keymap_options=lv3:ralt_switch
```

Lascia intatte le altre sezioni del file.

**Passo 6. .NET SDK** (Guida 2, sezione 1). Usa `wget`, non `curl`:

```
cd ~
wget https://dot.net/v1/dotnet-install.sh
chmod +x dotnet-install.sh
./dotnet-install.sh
```

**Passo 7. VS Code** (Guida 2, sezioni 2 e 5):

```
wget -O /var/tmp/code.deb "https://update.code.visualstudio.com/latest/linux-deb-arm64/stable"
sudo apt install -y /var/tmp/code.deb
```

Alla domanda sul repository Microsoft rispondi **Sì**. Poi la chiave (senza, `apt update` dà `Missing key`):

```
wget -O /var/tmp/microsoft.asc https://packages.microsoft.com/keys/microsoft.asc
sudo gpg --dearmor --yes -o /usr/share/keyrings/microsoft.gpg /var/tmp/microsoft.asc
sudo apt update
rm /var/tmp/code.deb /var/tmp/microsoft.asc
```

**Passo 8. Rider** (Guida 3). L'archivio è quello scaricato a mano (qui nella cartella `~/Downloads`; se è in `/mnt/shared/Download`, cambia il percorso):

```
gzip -t ~/Downloads/JetBrains.Rider-2026.3-aarch64.tar.gz && echo OK
```

Deve stampare `OK`. Poi:

```
tar -xzf ~/Downloads/JetBrains.Rider-2026.3-aarch64.tar.gz -C ~/opt
ls ~/opt
```

Rinomina la cartella estratta (usa il nome che vedi con `ls`; con Rider è del tipo `JetBrains Rider-2026.3`, con lo spazio):

```
mv ~/opt/JetBrains\ Rider-2026.3 ~/opt/rider
```

Aggiungi la riga di X11 alle opzioni (Guida 3, sezione 4c):

```
nano ~/opt/rider/bin/rider64.vmoptions
```

In fondo, su una riga nuova: `-Dawt.toolkit.name=XToolkit`

**Passo 9. DataGrip** (Guida 4). Stessi passi:

```
gzip -t ~/Downloads/datagrip-2026.3-aarch64.tar.gz && echo OK
tar -xzf ~/Downloads/datagrip-2026.3-aarch64.tar.gz -C ~/opt
mv ~/opt/DataGrip-2026.3 ~/opt/datagrip
nano ~/opt/datagrip/bin/datagrip64.vmoptions
```

In fondo a `datagrip64.vmoptions`, su una riga nuova: `-Dawt.toolkit.name=XToolkit`

**Passo 10. Font Cascadia Code** (Guida 5). Da riga di comando (sostituisci `<versione>` con il nome vero dello zip):

```
mkdir -p /var/tmp/cascadia ~/.local/share/fonts
unzip -q ~/Downloads/CascadiaCode-<versione>.zip -d /var/tmp/cascadia
find /var/tmp/cascadia -path '*/ttf/static/*.ttf' -exec cp {} ~/.local/share/fonts/ \;
fc-cache -f
rm -rf /var/tmp/cascadia
```

In alternativa, da XFCE con Thunar: estrai lo zip (tasto destro, "Estrai qui"), copia i file `.ttf` della cartella `ttf/static` in `~/.local/share/fonts` e lancia `fc-cache -f`.

**Passo 11. Google Chrome (facoltativo)** (Guida 5, sezione 3). Con il `.deb` scaricato a mano:

```
sudo apt install -y ~/Downloads/google-chrome-stable_current_arm64.deb
```

**Passo 12. ONLYOFFICE (facoltativo)** (Guida 5, sezione 5). Dal repository ufficiale. Una riga alla volta:

```
mkdir -p -m 700 ~/.gnupg
gpg --no-default-keyring --keyring gnupg-ring:/tmp/onlyoffice.gpg --keyserver hkp://keyserver.ubuntu.com:80 --recv-keys CB2DE8E5
```

```
chmod 644 /tmp/onlyoffice.gpg
sudo chown root:root /tmp/onlyoffice.gpg
sudo mv /tmp/onlyoffice.gpg /usr/share/keyrings/onlyoffice.gpg
```

```
echo 'deb [signed-by=/usr/share/keyrings/onlyoffice.gpg] https://download.onlyoffice.com/repo/debian squeeze main' | sudo tee -a /etc/apt/sources.list.d/onlyoffice.list
```

```
sudo apt update
sudo apt install -y onlyoffice-desktopeditors
```

Questi comandi sono quelli provati sul tablet il 21/11/2026 (chiave, `apt update` senza errori, pacchetto riconosciuto dal repository). L'installazione dal repository su una VM nuova, invece, non è stata provata.

**Passo 13. Riavvio e accessi.** Come per lo script: chiudi e riapri l'app Terminale (Weston legge `weston.ini` solo all'avvio), avvia XFCE (Guida 1, sezione 5) e accedi agli account in VS Code, Rider, DataGrip e Chrome. Alla prima richiesta del portachiavi, password **vuota** (Invio).

## 7. Verifica finale

Dopo il ripristino, controlla uno per uno:

| Prova | Atteso |
|---|---|
| `~/start-xfce.sh` da xterm | XFCE a schermo intero, con pannelli e icone come prima |
| `AltGr` + `\` e `Shift` + `AltGr` + `\` in xfce4-terminal, VS Code, Rider | `<` e `>` |
| `dotnet --info` in un terminale di XFCE | SDK in `/home/droid/.dotnet` |
| `echo $DISPLAY $GDK_BACKEND` in un **nuovo** terminale di XFCE | `:5 x11` |
| Rider e DataGrip dal menu `Applications > Development` | Si aprono e si comportano come finestre normali |
| `dbus-send --session --print-reply --dest=org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus.ListNames \| grep -i secret` | `org.freedesktop.secrets` |
| VS Code | Nessun errore sul portachiavi; font Cascadia Code con legature |
| Tasto destro su un archivio in Thunar | "Estrai qui", anche con archivi grandi |
| Icona **Trash** sul desktop, e cancellare un file in Thunar | L'icona c'è e il file finisce nel cestino. Se manca: `gvfs` (installato dal passo 1) e `Settings > Desktop > Icons`, spunta **Trash** |
| `sudo apt update` | Nessun errore `Missing key` |

## 8. Cosa NON è coperto

- **I tuoi progetti e documenti**: copiali a mano, con Thunar, in una cartella di `/mnt/shared/Download` e poi su Google Drive. Sono la parte più importante.
- **I token del portachiavi** (`~/.local/share/keyrings`): conviene rifare l'accesso.
- **Estensioni e impostazioni degli editor**: arrivano dalla sincronizzazione degli account (VS Code, Rider, DataGrip), non dal kit.
- **Lo scrcpy e la tastiera sul PC**: non fanno parte della VM (vedi il riepilogo).
- Il **DPI** e le altre impostazioni di XFCE sono nel kit (cartella `xfce4`), ma `displays.xml` può riferirsi alla risoluzione di prima: se l'output è diverso, controlla `-geometry` in `start-xfce.sh` (Guida 1, sezione 1).
- Se nella VM nuova `~/.config/weston.ini` ha già una sezione `[keyboard]` senza `keymap_layout`, lo script ne aggiunge una seconda: controlla il file.

## 9. Stato della verifica

- **Backup (sezione 3)**: la procedura è quella fatta davvero per creare il kit attuale, con Thunar.
- **Verificato**: la sintassi dello script (`bash -n`); gli indirizzi di download di Rider, DataGrip, VS Code e `dotnet-install.sh` (risposta 200); la logica delle modifiche a `weston.ini` e alle `vmoptions`, su copie temporanee, anche in caso di rilancio (la riga non si duplica).
- **Non verificato**: l'esecuzione completa su una VM nuova, con lo script o a mano. Nessuno dei due metodi è mai stato eseguito su una VM pulita: la prima volta che serve davvero, tieni questa guida aperta e controlla ogni passo.
- **Non verificato**: il ripristino manuale (sezione 6) è scritto dalle guide e dallo script, non provato passo passo. I singoli comandi (`apt`, `wget`, installazione di .NET e VS Code, `gpg`, estrazione degli archivi JetBrains) sono quelli già usati davvero sul tablet.
- **Non verificato**: il nome esatto dei file e della cartella dentro gli archivi scaricati in futuro (versioni diverse da 2026.3). Lo script legge il nome della cartella dall'archivio; a mano va letto con `ls`.
