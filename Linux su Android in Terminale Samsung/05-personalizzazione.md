# Guida 5 – Personalizzazione dell'ambiente

Prerequisiti: [Guida 1](./01-terminale-android-xfce.md) (XFCE funzionante), e per i punti sugli editor le [Guida 2](./02-dotnet-vscode.md), [Guida 3](./03-rider.md) e [Guida 4](./04-datagrip.md).

Qui si raccolgono i componenti aggiunti per rendere l'ambiente più comodo. Ogni sezione indica cosa è verificato sul tablet e cosa no.

## Indice

1. [Font Cascadia Code](#1-font-cascadia-code)
2. [Audio: non disponibile nella VM](#2-audio-non-disponibile-nella-vm)
3. [Google Chrome](#3-google-chrome)
4. [Aspetto: icone, temi, font di sistema, Whisker menu](#4-aspetto-icone-temi-font-di-sistema-whisker-menu)
5. [Suite office: ONLYOFFICE](#5-suite-office-onlyoffice)
6. [Grafica accelerata (`virglrenderer`): non attiva](#6-grafica-accelerata-virglrenderer-non-attiva)

---

## 1. Font Cascadia Code

### Cos'è

**Cascadia Code** è un font a spaziatura fissa creato da Microsoft per Windows Terminal e VS Code, pensato per scrivere codice. Ha le **legature**: sequenze come `=>`, `!=`, `->`, `==` vengono disegnate come un unico simbolo.

Il pacchetto contiene più famiglie:

| Famiglia | Descrizione |
|---|---|
| `Cascadia Code` | Con legature |
| `Cascadia Mono` | Senza legature |
| `Cascadia Code PL` / `Cascadia Mono PL` | Con i simboli Powerline (per prompt personalizzati) |
| `Cascadia Code NF` / `Cascadia Mono NF` | Con le icone *Nerd Font* (per terminali e prompt con icone) |

Per un uso normale negli editor basta `Cascadia Code` (o `Cascadia Mono`, se non vuoi le legature).

### Installazione

1. Scarica l'ultima versione da `github.com/microsoft/cascadia-code/releases` (file zip `CascadiaCode-<versione>.zip`). Dal browser della VM finisce in `~/Downloads`.
2. Estrai lo zip (tasto destro, "Estrai qui", Guida 1 sezione 7b).
3. Usa **solo i file della cartella `ttf/static`**: sono i caratteri con un peso ciascuno (Regular, Bold, Italic…). Le cartelle `ttf` (variabili), `otf` e `woff2` non servono, e metterle insieme crea font doppi.
4. Copia i file nella cartella dei font dell'utente:
   ```
   mkdir -p ~/.local/share/fonts
   cp ~/Downloads/<cartella estratta>/ttf/static/*.ttf ~/.local/share/fonts/
   ```
   (`<cartella estratta>` va sostituita con il nome vero; si completa con `Tab`.) Non serve `sudo`: il font vale per il tuo utente.
5. Aggiorna la cache dei font:
   ```
   fc-cache -f
   ```

### Verifica

```
ls ~/.local/share/fonts
fc-list : family | grep -i cascadia | sort -u
```

Il primo comando deve elencare file tipo `CascadiaCode-Regular.ttf` e `CascadiaCodeNF-Bold.ttf`. Il secondo deve mostrare le famiglie `Cascadia Code`, `Cascadia Code NF`, `Cascadia Code PL`, `Cascadia Mono`, `Cascadia Mono NF` e `Cascadia Mono PL`. Verificato sul tablet.

Attenzione: `wc -l` (con la **L** minuscola) conta le righe. Con il numero `1` al posto della `l` dà `invalid option`.

### Usarlo negli editor

> **Stato: verificato in VS Code e Rider** (si vedono le legature). Non controllati: DataGrip e xfce4-terminal.

Riavvia le applicazioni dopo aver installato il font: leggono l'elenco dei font solo all'avvio.

- **VS Code:** `Settings`, cerca `font family`, e in `Editor: Font Family` scrivi `'Cascadia Code', monospace`. Per le legature, `Editor: Font Ligatures` attivo.
- **Rider e DataGrip:** `Settings > Editor > Font`, campo *Font*, scegli `Cascadia Code`. Opzione *Enable ligatures* per le legature.
- **xfce4-terminal:** `Edit > Preferences > Appearance`, *Use system font* disattivato, poi scegli `Cascadia Mono` o `Cascadia Code`.

Se usi la sincronizzazione delle impostazioni di VS Code e Rider, il nome del font arriva da solo, ma il font va comunque installato nella VM, altrimenti gli editor usano un font di ripiego.

## 2. Audio: non disponibile nella VM

> **Stato: provato, non funziona** (Terminale Android su One UI 9 / Android 17). Non è un errore della nostra configurazione.

La VM vede una scheda audio, ma da lì il suono non arriva al tablet. Per ascoltare musica o video usa le app di Android (per esempio Amazon Music).

#### Cosa è stato provato

1. La scheda esiste: `cat /proc/asound/cards` mostra `virtio-snd - VirtIO SoundCard`, e `ls /dev/snd` mostra `controlC0`, `pcmC0D0p` (riproduzione), `pcmC0D0c` (registrazione).
2. Strumenti di prova: `sudo apt install -y alsa-utils pulseaudio-utils` (`pulseaudio` c'era già).
3. `speaker-test -t sine -f 440 -l 1` (dispositivo `default`): parte senza errori, ma non si sente nulla.
4. `speaker-test -D hw:0,0 -t sine -f 440 -c 2 -l 1` (la scheda diretta): errore
   ```
   Unable to set hw params for playback: Connection timed out
   ```
   Il driver della VM chiede alla scheda di configurarsi e non riceve risposta.
5. `amixer -c 0 scontrols`: nessun controllo di volume.
6. `pactl list short sinks`: c'è solo `auto_null` (uscita finta) in stato `SUSPENDED`, quindi PulseAudio scarta il suono. Per questo il test del punto 3 non dà errori.
7. `speaker-test -D plughw:0,0 -t sine -f 440 -c 2 -l 1` (con conversione di formato): non funziona neanche questo.

#### Cosa significa

Il timeout sulla scheda diretta fa pensare che il lato Android del terminale non gestisca l'audio in questa versione. È la spiegazione più probabile, non confermata. Non si risolve cambiando impostazioni dentro la VM. Lo si potrebbe rivalutare dopo un aggiornamento di Android o del Terminale: basta ripetere il punto 4.

Gli strumenti `alsa-utils` e `pulseaudio-utils` non servono: si possono lasciare o togliere (`sudo apt remove alsa-utils pulseaudio-utils`).

## 3. Google Chrome

> **Stato: verificato sul tablet.** Chrome si installa, si apre, e l'accesso con l'account Google e la sincronizzazione funzionano.

Esiste il pacchetto per ARM: `google-chrome-stable_current_arm64.deb`.

1. Scarica il `.deb` arm64 da `google.com/chrome` (con Firefox della VM): finisce in `~/Downloads`.
2. Installa (senza `curl`: il file è già scaricato):
   ```
   sudo apt install -y ~/Downloads/google-chrome-stable_current_arm64.deb
   ```
3. Si apre da `Applications > Internet` o con `google-chrome` nel terminale di XFCE. Il `.deb` aggiunge anche un repository Google per gli aggiornamenti: con `sudo apt update && sudo apt upgrade` si aggiorna insieme al sistema.

Verificato: dopo l'installazione `sudo apt update` non dà errori sul repository di Google (nessun problema di chiave, a differenza di VS Code, Guida 2 sezione 5).

## 4. Aspetto: icone, temi, font di sistema, Whisker menu

> **Stato: verificato sul tablet.** I pacchetti, le scelte fatte e `xfonts-base` sono provati. I valori esatti di opacità, cursore, pannelli e sfondo sono **letti dai file di configurazione** nella cartella `xfce4` del kit (copiata il 13/11/2026), non da una prova in più.

Tutto viene dai repository Debian (niente archivi da scaricare e scompattare a mano): si installa con `apt`, si aggiorna con il sistema e si ripristina con un comando. Le impostazioni si fanno da XFCE, in `Settings`.

```
sudo apt install -y papirus-icon-theme arc-theme greybird-gtk-theme fonts-inter xfce4-whiskermenu-plugin bibata-cursor-theme
```

#### Icone: Papirus

`Settings > Appearance > Icons`: **Papirus**. Le tre varianti (`Papirus`, `Papirus-Light`, `Papirus-Dark`) hanno le stesse icone colorate: cambiano le **icone simboliche** piccole (frecce, pulsanti delle barre, pannello), scure o chiare. Con un tema scuro dei controlli si usa **Papirus-Dark**. Nei repository c'è una versione recente (20250501); se hai in `~/.icons` o `~/.local/share/icons` un archivio estratto a mano con lo stesso nome, toglilo per non avere due copie.

#### Tema dei controlli e delle finestre

Nei repository ci sono `arc-theme` e `greybird-gtk-theme`; `materia-gtk-theme` e `numix-gtk-theme` non ci sono.

- `Settings > Appearance > Style`: **Arc-Dark** (pulsanti, menu, barre; esistono anche `Arc`, `Arc-Darker`, `Greybird`, `Greybird-dark`).
- `Settings > Window Manager > Style`: **Greybird-dark** (bordi e barra del titolo).

Il misto Arc-Dark + Greybird-dark è una scelta di gusto: sono due temi scuri e l'insieme è coerente. Se qualcosa stona, allinea i due nomi.

VS Code, Rider e DataGrip usano il proprio tema interno: non seguono Arc-Dark, ma la cornice è quella di Greybird-dark.

#### Font di sistema: Inter

Nei repository: `fonts-inter` (versione 4.1). Cercati ma assenti: `fonts-ibm-plex`.

- `Settings > Appearance > Fonts`, **Default Font**: `Inter`.
- `Settings > Window Manager > Style`, **Title Font**: `Inter` in grassetto.

**Cascadia Code resta quello installato a mano** (sezione 1): serve solo a editor e terminale. Esiste anche `fonts-cascadia-code` nei repository (versione 2407.24-1), ma non è stato installato per non avere due copie dello stesso font, e perché non sappiamo se contiene le varianti `NF` e `PL` che abbiamo già.

#### xterm: errore `cannot load font`

`xterm: cannot load font "-misc-fixed-medium-r-semicondensed--13-120-75-75-c-60.iso10646-1"`: xterm si apre lo stesso con un font di ripiego, ma manca il pacchetto dei font bitmap di X11.

```
sudo apt install -y xfonts-base
```

Verificato: dopo l'installazione l'errore è sparito. Probabilmente il pacchetto era stato tolto da un `apt autoremove` dopo aver rimosso i programmi di prova (`glmark2`, `mesa-utils`): per questo ora è nell'elenco dei pacchetti di base. Se l'errore resta: `DISPLAY=:5 xset fp rehash`, poi riapri xterm.

#### Whisker menu

`xfce4-whiskermenu-plugin` è un menu con ricerca e categorie, al posto di `Applications`. Si aggiunge al pannello da `Panel > Panel Preferences > Items`, tasto `+`. Nel nostro pannello è il primo elemento di quello in alto. Impostazioni attuali (dal file): `view-mode` 0 (non verificato cosa significhi: lo si vede aprendo il menu), larghezza 600 e altezza 800, il cambio di categoria avviene passando il mouse sopra (`hover-switch-category`), con il titolo del pulsante visibile.

#### Puntatore: Bibata

Nei repository Debian c'è `bibata-cursor-theme` (verificato: ha un `Candidate`). Scelta fatta in `Settings > Mouse and Touchpad > Theme`: **Bibata-Modern-Ice** (puntatore bianco), dimensione **28**. Somiglia a quello del tablet.

#### Trasparenze delle finestre

Si impostano in `Settings > Window Manager Tweaks > Compositor` (compositore attivo). Valori attuali, in percentuale:

| Impostazione | Valore |
|---|---|
| Finestra non selezionata | 86 |
| Finestra durante il trascinamento | 86 |
| Finestra durante il ridimensionamento | 100 |
| Bordi e barra del titolo delle finestre (`frame_opacity`) | 100 |
| Popup (`popup_opacity`) | 100 |

Per le finestre di lavoro la piena opacità resta: la trasparenza compare solo quando clicchi altrove e mentre trascini. Sul tablet la grafica è disegnata dalla CPU (`llvmpipe`): se in qualche momento senti scatti, il compositore è il primo sospetto.

#### Pannelli

Due pannelli, entrambi con sfondo a **trasparenza 20** (valore alpha 0,2) e bordo (margine) di **2**:

- **In alto** (30 px): Whisker menu, elenco delle finestre, selettore dei 4 spazi di lavoro, area di notifica, orologio e pulsanti di azione (blocco, sospensione, spegnimento, logout).
- **In basso**, il "dock" (45 px, centrato, con nascondimento automatico: `autohide-behavior` 1, che in XFCE è la modalità «intelligente»): mostra il desktop, File Manager, Application Finder, menu della cartella `/home/droid`, poi Chrome e Firefox, poi VS Code, Rider, DataGrip e il terminale, e come ultima icona a destra ONLYOFFICE. Valori letti dal file nel kit del 13/11/2026 alle 17:50. Dopo di allora è stata aggiunta l'icona di **Google Drive**, ultima a destra (25/11/2026). Non è nel kit del 13/11 e **va rifatta a mano su una VM nuova**: in Chrome, `Installa Google Drive` (voce "Installa come app"), che crea `~/.local/share/applications/chrome-aghbiahbpaijignceidepookljebhfak-Default.desktop` (`Exec=/opt/google/chrome/google-chrome --profile-directory=Default --app-id=aghbiahbpaijignceidepookljebhfak`, icona in `~/.local/share/icons/hicolor/512x512/apps/`), poi il lanciatore del pannello si crea da quella voce del menu `Applications`. Il lanciatore del pannello da solo non basta: dipende dall'app installata in Chrome. Non verificato: che su una VM nuova l'identificativo dell'app resti lo stesso.

I lanciatori del dock sono file `.desktop` in `~/.config/xfce4/panel/launcher-NN/`, già nel kit. Il font dell'orologio è ancora `Sans 11`, non Inter.

#### Sfondo

Immagine **`debian-baby.jpg`** (Tux da piccolo con il logo Debian), copiata in `~/Pictures` e scelta da `Settings > Desktop > Background`. Nel file di configurazione c'è solo il percorso (`/home/droid/Pictures/debian-baby.jpg`): lo **stile** (zoom o altro) non è impostato, quindi vale il valore predefinito di XFCE.

Attenzione al ripristino: la configurazione è legata al nome dello schermo, `monitorXWAYLAND0` nel file. Se su una VM nuova lo schermo ha un nome diverso, lo sfondo non viene applicato e va scelto di nuovo da `Settings > Desktop`. Non è stato provato. L'immagine sta nel kit, nella cartella `sfondi`.

#### Impostazioni attuali (promemoria)

| Cosa | Valore | File |
|---|---|---|
| Tema controlli | Arc-Dark | `xsettings.xml` |
| Icone | Papirus-Dark | `xsettings.xml` |
| Font di sistema | Inter 11 | `xsettings.xml` |
| Cursore | Bibata-Modern-Ice, 28 | `xsettings.xml` |
| DPI | 96 | `xsettings.xml` |
| Tema finestre e titolo | Greybird-dark, Inter Bold 11 | `xfwm4.xml` |
| Spazi di lavoro | 4 | `xfwm4.xml` |
| Sfondo | `/home/droid/Pictures/debian-baby.jpg` | `xfce4-desktop.xml` |
| Dimensione icone del desktop | 46, font 11 | `xfce4-desktop.xml` |

I file stanno in `~/.config/xfce4/xfconf/xfce-perchannel-xml/`.

#### Dialoghi dei pannelli che "spariscono"

Il dialogo delle proprietà dell'orologio (o di altri plugin) non ha un pulsante nell'elenco delle finestre: se clicchi su un'altra finestra, ci finisce **dietro**. Non è un difetto. Per ritrovarlo sposta o minimizza la finestra che lo copre, oppure `Alt` + `Tab`. (Con Rider era un'altra cosa: Guida 3, sezione 4c.)

#### Ripristino

I pacchetti sono già nell'elenco di `ripristina.sh` e della Guida 6. Le impostazioni tornano ricopiando la cartella `xfce4` del kit. Dopo ogni modifica importante ai pannelli o al tema, **rifai la copia di `~/.config/xfce4` nel kit** (Guida 6, sezione 3) e ricarica su Drive.

## 5. Suite office: ONLYOFFICE

> **Stato: verificato sul tablet** che si installa, si apre e va veloce (parole dell'utente: "velocissimo"), e che con il **repository ufficiale** `apt` lo riconosce e lo aggiorna. **Non verificato**: la fedeltà su documenti Word veri e complessi e la lingua dell'interfaccia.

#### Perché ONLYOFFICE e non LibreOffice

I documenti si scambiano con altri in formato Microsoft (`.docx`, `.xlsx`, `.pptx`). **ONLYOFFICE usa quei formati come formato nativo**; LibreOffice lavora in ODF e li converte, e in documenti complessi può spostare impaginazione, tabelle o stili. Esiste un pacchetto per arm64.

LibreOffice resta il piano B: è nei repository Debian (`sudo apt install -y libreoffice libreoffice-gtk3 libreoffice-l10n-it libreoffice-help-it`) e per i font compatibili con quelli Microsoft servono `fonts-crosextra-carlito` (Calibri) e `fonts-crosextra-caladea` (Cambria). Non l'abbiamo installato né controllato nei repository.

#### Installazione consigliata: repository ufficiale

Con il repository ONLYOFFICE il pacchetto si aggiorna insieme al sistema (`sudo apt update && sudo apt upgrade`), senza scaricare un nuovo `.deb`. La procedura è quella del sito ufficiale, provata sul tablet. Nel terminale di XFCE, una riga alla volta:

1. Scarica la chiave del repository (identificativo `CB2DE8E5`):
   ```
   mkdir -p -m 700 ~/.gnupg
   gpg --no-default-keyring --keyring gnupg-ring:/tmp/onlyoffice.gpg --keyserver hkp://keyserver.ubuntu.com:80 --recv-keys CB2DE8E5
   ```
   Deve stampare `public key "Ascensio System Limited (ONLYOFFICE)" imported` e `imported: 1`.
2. Installala nel posto dove `apt` la cerca:
   ```
   chmod 644 /tmp/onlyoffice.gpg
   sudo chown root:root /tmp/onlyoffice.gpg
   sudo mv /tmp/onlyoffice.gpg /usr/share/keyrings/onlyoffice.gpg
   ls -l /usr/share/keyrings/onlyoffice.gpg
   ```
   L'ultimo comando deve mostrare `-rw-r--r-- 1 root root`.
3. Aggiungi il repository (il nome della distribuzione, `squeeze`, è quello del sito: il pacchetto è compatibile con Debian recenti):
   ```
   echo 'deb [signed-by=/usr/share/keyrings/onlyoffice.gpg] https://download.onlyoffice.com/repo/debian squeeze main' | sudo tee -a /etc/apt/sources.list.d/onlyoffice.list
   cat /etc/apt/sources.list.d/onlyoffice.list
   ```
   Il file deve contenere **una sola** riga: `tee -a` aggiunge, quindi rilanciare il comando la duplica.
4. Aggiorna l'elenco e controlla:
   ```
   sudo apt update
   apt-cache policy onlyoffice-desktopeditors
   ```
   `apt update` deve mostrare le righe di `download.onlyoffice.com` (anche `main arm64 Packages`) senza errori. Se non è ancora installato:
   ```
   sudo apt install -y onlyoffice-desktopeditors
   ```
   Prima di confermare, guarda l'elenco: può includere `onlyoffice-desktopeditors-help` (circa 235 MB, non verificato se viene trascinato).
5. Si apre da `Applications > Office` o dal Whisker menu.

**Verificato sul tablet (21/11/2026):** il repository ha pacchetti **arm64** (versioni 9.2.1 fino a 10.0.0-169); chiave importata; `apt update` senza errori; con il pacchetto già installato dal `.deb`, `apt-cache policy` mostra `Installed: 10.0.0-169` e `Candidate: 10.0.0-169`, con il repository nell'elenco delle versioni. Quindi il pacchetto installato a mano è gestito dal repository, e non servono né disinstallazione né reinstallazione.

Se il comando `gpg` con `hkp://...:80` fosse bloccato dalla rete (non è successo), non è stato provato `hkps://`.

#### Alternativa: `.deb` scaricato a mano (la prima installazione)

Prima del repository ONLYOFFICE è stato installato così. Funziona, ma non aggiunge un repository e quindi **non si aggiorna con `apt upgrade`**.

1. Scarica il `.deb` arm64 (circa 272 MB) con il browser della VM:
   ```
   https://download.onlyoffice.com/install/desktop/editors/linux/onlyoffice-desktopeditors_arm64.deb
   ```
2. Installa:
   ```
   sudo apt install -y ~/Downloads/onlyoffice-desktopeditors_arm64.deb
   ```

Dopo l'installazione dal `.deb`, `sudo apt update` non mostrava righe su ONLYOFFICE e in `/etc/apt/sources.list.d/` non c'era alcun file di ONLYOFFICE (verificato). Dopo l'installazione puoi cancellare il `.deb` da `~/Downloads`.

## 6. Grafica accelerata (`virglrenderer`): non attiva

> **Stato: provato il 25/11/2026, non funziona** su questo tablet (Galaxy Tab S11 Ultra, One UI 9, Android 17). Non è un errore della nostra configurazione.

#### Il metodo e la sua origine

Articoli come quello di Android Authority (luglio e agosto 2025) descrivono questo metodo: creare in memoria interna la cartella `linux` e dentro un file **vuoto** chiamato `virglrenderer` (senza estensione), poi riaprire l'app Terminale. Se funziona compare un avviso "VirGL is enabled". Le fonti lo riferiscono ai **Pixel con Android 16 Canary**; un sito aggiunge che non era disponibile per Samsung e altri produttori (fonte secondaria, non verificata).

#### Cosa è stato provato

1. File creato da un'app di Android: `/sdcard/linux/virglrenderer`. Dalla VM risulta come `/mnt/shared/linux/virglrenderer`, 0 byte, permessi `-rwxrwx---` (verificato con `ls -la /mnt/shared/linux`).
2. App Terminale riaperta, poi **tablet riavviato**. La VM è risultata avviata dopo la creazione del file (`uptime -s` dà 16:21, file delle 16:12). L'avviso "VirGL enabled" non è mai comparso.
3. `ls /dev/dri` mostra `card0` e `renderD128`: la VM ha un dispositivo grafico, ma questo non significa che sia accelerato.
4. `cat /proc/cmdline` **non contiene** `gfxstream` né `virgl`. Lo script di sistema `/etc/profile.d/activate_display.sh` della VM cerca `gfxstream_enabled` in quella riga: l'host non ha avviato la VM con la grafica accelerata.
5. `glxinfo -B | grep -i -E "renderer|accelerated"` (serve `mesa-utils`): `Accelerated: no`, renderer `zink Vulkan 1.4 (llvmpipe (LLVM 19.1.7, 128 bits) (MESA_LLVMPIPE))`. È ancora il renderer software di Mesa, che gira sulla CPU. Se il valore `zink` sia nuovo o fosse già così, non è stato controllato.

#### Cosa significa

Su questa versione l'host non attiva la grafica accelerata con quel file. Potrebbe cambiare con aggiornamenti di Android o dell'app Terminale: basta ripetere il controllo del punto 4 (`cat /proc/cmdline`) e cercare `gfxstream`. Il file `virglrenderer` può restare dov'è: non causa danni.

Misura di riferimento della grafica software: `glmark2` Score **229** (sezione "Grafica" del documento di ripartenza).

## Da aggiungere

Elenco dei prossimi componenti, da documentare man mano che li installiamo.
