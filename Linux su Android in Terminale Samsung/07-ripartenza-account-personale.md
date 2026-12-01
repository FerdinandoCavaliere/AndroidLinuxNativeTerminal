# Ripartenza: ambiente Linux sul Galaxy Tab S11 Ultra

Documento di passaggio, scritto per riprendere il lavoro da un'altra sessione o da un altro account Copilot, senza memoria di quella precedente. Aggiornato al **13/11/2026**. Sostituisce `00-riepilogo-sessione.md`, che resta come storico (alcune voci "da fare" lì sono già completate).

Non contiene credenziali né dati personali. Il nome utente `droid` è quello predefinito della VM.

## Come usarlo

Chi riprende (persona o assistente):
1. Leggi questo file, poi le guide `01`-`06` solo per la parte che serve.
2. **Non rifare ciò che è già verificato** (sezione 4). Prima di cambiare qualcosa, chiedi cosa è successo dall'ultima volta.
3. Le cose non verificate sono segnate come tali, qui e nelle guide. Non trattarle come certe.

Messaggio per ripartire, da incollare all'inizio di una nuova chat (insieme a questo file e alle guide allegati):

> Sto riprendendo il lavoro descritto nel file `07-ripartenza-account-personale.md`. Leggi il file e le guide allegate, poi dimmi in breve cosa hai capito e cosa resta da fare. Rispondimi in italiano, in modo breve.

## 1. Obiettivo e ambiente

Ambiente di sviluppo e lavoro completo sul tablet Samsung, dentro l'app **Terminale** di Android (opzioni sviluppatore), che esegue una **VM Debian vera**, non un ambiente emulato come Termux/proot. Prestazioni molto buone, molto meglio di proot (dove Rider era impraticabile).

| Cosa | Valore |
|---|---|
| Tablet | Samsung Galaxy Tab S11 Ultra, One UI 9, Android 17 |
| VM | Debian 13 "trixie" arm64, utente `droid`, 6 GB di RAM (all'inizio 4 GB), disco virtuale ~209 GB. `-Xmx` predefiniti: Rider 2048m, DataGrip 750m. `systemd-zram-generator` è installato (zram probabilmente attivo, non verificato con `swapon --show`) |
| Grafica | Weston dell'app Terminale, XFCE 4.20 su Xwayland `:5` separato (`llvmpipe`, quindi disegnata dalla CPU) |
| Schermo | modalità "metà" dell'app, output 1480x924 |
| Tastiera durante lo sviluppo | tastiera ISO italiana del portatile, via `scrcpy --mouse=uhid --keyboard=uhid --no-video` |
| Cartella condivisa con Android | `/mnt/shared` (`/mnt/shared/Download` = cartella Download di Android) |

Installato e funzionante: XFCE (con Whisker menu e dock), Firefox ESR, Google Chrome, VS Code con C# Dev Kit, .NET SDK (`~/.dotnet`), JetBrains Rider (`~/opt/rider`), JetBrains DataGrip (`~/opt/datagrip`), ONLYOFFICE Desktop Editors, Thunar con "Estrai qui", portachiavi, font Cascadia Code e Inter, temi e icone.

## 2. File di questa cartella

| File | Contenuto |
|---|---|
| `01-terminale-android-xfce.md` | Abilitazione del terminale, pacchetti, XFCE, `start-xfce.sh`, fuso orario, portachiavi, tastiera, archivi, problemi |
| `02-dotnet-vscode.md` | .NET SDK, VS Code, chiave apt Microsoft, C# Dev Kit |
| `03-rider.md` | Rider: download, estrazione, lanciatore, `XToolkit` |
| `04-datagrip.md` | DataGrip: download, estrazione, lanciatore, `XToolkit` |
| `05-personalizzazione.md` | Font, audio (non funziona), Chrome, aspetto, ONLYOFFICE |
| `06-backup-ripristino.md` | Backup (il kit) e ripristino con script o a mano |
| `kit/` | I file di configurazione veri della VM e `ripristina.sh` |
| `00-riepilogo-sessione.md` | Storico della prima sessione |

Il kit: `.bashrc`, `start-xfce.sh`, `weston.ini`, `xkb/symbols/itfix`, `keyring.desktop`, `xarchiverrc`, `rider.desktop`, `datagrip.desktop`, `rider64.vmoptions`, `datagrip64.vmoptions`, `xfce4/` (pannelli, tema, icone, font, cursore), `sfondi/debian-baby.jpg`, `pacchetti.txt`, e (solo riferimento) `tastiera.xkb`, `weston.ini.bak`, `weston.env`. `ripristina.sh` è scritto sul PC e non esiste nella VM.

## 3. Come funziona il lavoro con l'utente

- **Non può copiare e incollare dalla chat al terminale.** Quindi: comandi brevi digitati a mano, **uno alla volta**, dicendo **dove** lanciarli (terminale normale dell'app, xterm, terminale di XFCE). I file e gli script si scrivono sul PC, si portano sul tablet via Google Drive e si lanciano con un comando corto.
- **Dentro XFCE** il copia e incolla tra applicazioni funziona (verificato): da Mousepad si copia nel terminale con `Ctrl+Shift+V`. Quindi se le guide sono sul tablet, i comandi lunghi si copiano da lì.
- Scrive in italiano e preferisce risposte brevi. Vuole sapere **cosa è verificato e cosa no**.
- Vuole le guide Markdown scritte dall'assistente, in modalità agente, e aggiornate man mano. Ogni novità va in guida, nel kit e in `ripristina.sh` (e quindi nella Guida 6).
- Preferisce pacchetti dai repository Debian ad archivi scaricati a mano, quando ci sono. Non gli piace un sistema che imita un altro (niente icone in stile macOS).
- I messaggi di errore li porta con screenshot o copiati a mano. Spesso c'è un errore di battitura nel comando: controllare prima quello.
- Fa i download grandi a mano dal browser della VM (Rider, DataGrip, Chrome, font). ONLYOFFICE no: si installa dal repository.

## 4. Fatto e verificato sul tablet

- **XFCE** a schermo intero, procedura giornaliera: dal terminale normale `DISPLAY=:0 xterm &`, poi schermo intero dell'app, poi in xterm `~/start-xfce.sh`. Lanciato da altrove XFCE compare come finestra spostata.
- **Tastiera**: layout `itfix` (derivato da `it`, con `< >` su `AltGr` + `\`) in `~/.config/xkb/symbols/itfix`, e `keymap_layout=itfix`, `keymap_options=lv3:ralt_switch` in `~/.config/weston.ini`. Con questo **non servono più** `xkbcomp`, `tastiera.xkb` né `xmodmap`. `< > [ ] { } ~` funzionano in terminale, VS Code e Rider.
- **Finestre di Rider e DataGrip che sparivano**: usavano il toolkit Wayland nativo (`WLToolkit`), fuori da XFCE. Rimedio: riga `-Dawt.toolkit.name=XToolkit` in fondo a `rider64.vmoptions` e `datagrip64.vmoptions`. Va rimessa dopo ogni aggiornamento che sostituisce la cartella.
- **App lanciate dal terminale di XFCE a schermo intero**: lo script di sistema `/etc/profile.d/activate_display.sh` rimette `DISPLAY=:0` a ogni shell di login. Rimedio in `~/.bashrc`: `if [ "$XDG_SESSION_TYPE" = x11 ]; then export DISPLAY=:5 GDK_BACKEND=x11; fi`.
- **Portachiavi**: `gnome-keyring` e `libsecret-1-0`, più `~/.config/autostart/keyring.desktop` con `gnome-keyring-daemon --replace --start --components=secrets,pkcs11`. Il demone che parte da solo è su un bus D-Bus sbagliato. Password del portachiavi lasciata **vuota**. L'impostazione `LaunchGNOME` non serve.
- **"Estrai qui"**: `thunar-archive-plugin xarchiver`. Per gli archivi grandi `/tmp` (in RAM, 2,4 GB) si riempie: `preferred_temp_dir=/var/tmp` in `~/.config/xarchiver/xarchiverrc`, scritto a mano con Xarchiver chiuso (dall'interfaccia non si salva).
- **Fuso orario**: la VM parte in UTC. `sudo timedatectl set-timezone Europe/Rome`.
- **xterm**: serve `xfonts-base`, altrimenti `cannot load font` (probabilmente rimosso da un `apt autoremove`).
- **Aspetto**: tema controlli Arc-Dark, finestre Greybird-dark, icone Papirus-Dark, font Inter 11 (titolo Inter Bold 11), cursore Bibata-Modern-Ice 28, trasparenza finestre 86 per inattive e in trascinamento, pannelli a trasparenza 20, dock con Chrome, Firefox, VS Code, Rider, DataGrip, terminale, ONLYOFFICE. Sfondo `~/Pictures/debian-baby.jpg`. I valori esatti sono in `kit/xfce4/` e nella Guida 5, sezione 4.
- **Font Cascadia Code**: installato a mano da `ttf/static` in `~/.local/share/fonts` (esiste anche `fonts-cascadia-code` nei repository, non usato). Verificato in VS Code e Rider (legature).
- **C# Dev Kit** in VS Code: codice colorato, Actions, "C# Project Details".
- **Chrome** (`.deb` arm64) e **ONLYOFFICE** si installano e funzionano. Chrome dopo l'installazione non dà errori su `apt update`. ONLYOFFICE è installato dal `.deb` e poi collegato al **repository ufficiale** (`/etc/apt/sources.list.d/onlyoffice.list`, chiave in `/usr/share/keyrings/onlyoffice.gpg`, aggiunti il 21/11/2026): `apt` lo riconosce (versione 10.0.0-169) e si aggiorna con `apt upgrade`. Vedi Guida 5, sezione 5.
- **Aggiornamenti di sistema**: il 21/11/2026 `apt upgrade` ha portato la VM a Debian 13.8 (il repository ha cambiato la versione da 13.7 a 13.8). Dopo l'aggiornamento tutto ha continuato a funzionare, secondo l'utente. Non è stato controllato nel dettaglio quali pacchetti sono cambiati.
- **Termux** disinstallato (non conteneva nulla di usato).

## 5. Scoperte utili (da non rifare)

- `curl` va in *segmentation fault* sul redirect: usare `wget`.
- Un download grosso può risultare corrotto pur con la dimensione giusta: `gzip -t file && echo OK`, `md5sum`. `wget -c` dice "already fully retrieved" anche per file corrotti.
- `apt update` con `Missing key EB3E94ADBE1229CF` (VS Code): scaricare la chiave in un file con `wget -O /tmp/microsoft.asc ...`, poi `sudo gpg --dearmor --yes -o /usr/share/keyrings/microsoft.gpg /tmp/microsoft.asc`. Con la pipe diretta non funziona.
- `pkill -f "Xwayland :5"`, mai `pkill Xwayland` (chiude anche quello di Weston).
- `unset WAYLAND_DISPLAY` nello script di avvio è indispensabile, altrimenti schermo nero.
- `grep` con una riga che inizia con `-` va fatto con `grep -- ...`.
- I dialoghi delle proprietà dei pannelli finiscono dietro le altre finestre: non è un difetto.
- **Finestre che spariscono** (Rider, DataGrip, Mousepad e le app lanciate dal terminale di XFCE): sono problemi **dentro XFCE**, corretti con `XToolkit` e con `DISPLAY` nel `.bashrc`. Senza XFCE (app lanciate dal terminale normale, solo Weston) Rider e Mousepad funzionano, anche insieme nello stesso tab con `&`, finestre che si portano in primo piano senza sparire, tilde compresa; Rider è stato provato senza la riga `XToolkit`. DataGrip non provato. Il **terminale normale di Android** non scrive la tilde (usa la tastiera di Android, non Weston): si usa `$HOME` al posto di `~`.
- **Audio**: la VM ha una scheda `virtio-snd`, ma `speaker-test -D hw:0,0 ...` dà `Connection timed out`. Non funziona su questa versione. Test per riprovarlo dopo un aggiornamento: `speaker-test -D hw:0,0 -t sine -f 440 -c 2 -l 1` (servono `alsa-utils`, rimossi).
- **Grafica**: `llvmpipe` (CPU). `glmark2` Score 229, contro circa 120 in proot con virgl (confronto non rigoroso). Alcune scene pesanti vanno a 9 e 17 FPS. Il metodo del file vuoto `/sdcard/linux/virglrenderer` per attivare la grafica accelerata **non funziona** su questo tablet (provato il 25/11/2026 anche dopo il riavvio del tablet: nessun avviso, `/proc/cmdline` senza `gfxstream`, `Accelerated: no`). Dettagli e come riprovarlo: Guida 5, sezione 6.

## 6. Da fare e non verificato

Da fare:
1. **ONLYOFFICE**: provare un `.docx` complesso (tabelle, immagini) e controllare la lingua dell'interfaccia.
2. **VS Code**: provare `F5` in un progetto di prova (`Hello, World!`).
3. **`git`** nella VM: nome, e-mail, chiave SSH o token. Non configurato. Da documentare nella Guida 5 e nel kit.
4. **Test di `ripristina.sh`** e del ripristino manuale su una VM nuova: mai eseguiti end-to-end (verificata solo la sintassi, gli indirizzi di download e la logica di alcune modifiche su copie temporanee).
5. **Tastiera e mouse veri** (Bluetooth o ricevitore USB tramite hub, acquisto previsto tra qualche mese): vedere il piano in `00-riepilogo-sessione.md`, sezione "Test futuro". Domanda principale: `itfix` serve ancora o basta `it`? Il tasto `<>` arriva alla VM? **Esito parziale (30/11/2026, tastiera e mouse con dongle USB):** tutto come con scrcpy; il tasto `<>` **non arriva** (nemmeno a `evtest`), quindi `itfix` serve ancora. Non provato: il layout della tastiera fisica scelto in Android come possibile causa. **Bluetooth provato (30/11/2026): stesso comportamento del dongle USB**, quindi la connessione non cambia nulla. Il tasto `<>` funziona nelle app Android e nel terminale normale dell'app, quindi lo perde solo il passaggio verso la VM (causa non verificata). In xterm `< >` escono con `AltGr` + `\` (`itfix`). Nota: la **tastiera virtuale di Android** dentro XFCE manda tasti US e quindi scrive punteggiatura "sballata" con `itfix`: è il comportamento atteso, non un malfunzionamento (Guida 1, sezione 6).
6. **Audio**: riprovare dopo aggiornamenti di Android o del Terminale.

Non verificato:
- Se lo sfondo si applica su una VM nuova: la configurazione è legata al nome dello schermo `monitorXWAYLAND0`.
- Lo stile dello sfondo (non impostato nel file: vale quello predefinito di XFCE).
- Il significato di `view-mode` 0 del Whisker menu.
- Che l'impostazione del fuso resti dopo il riavvio della VM (è il comportamento normale di `timedatectl`).
- Il DPI attuale è 96; la Guida 1 parlava di 110 come punto di partenza.
- Che `ripristina.sh` e la Guida 6 funzionino con versioni di Rider/DataGrip diverse da 2026.3.

## 7. Prima di lasciare l'account aziendale

- **Copia l'intera cartella** `Linux su Android in Terminale Samsung` (guide, `kit`, questo file) su un supporto **personale**: è su disco del PC di lavoro. Il Google Drive su cui è caricato il kit è l'**account Google personale** dell'utente (confermato da lui), quindi il kit su Drive è già al sicuro; resta da copiare la versione che sta sul PC di lavoro (guide, `ripristina.sh`, questo file) se non è già su Drive.
- Il kit non contiene credenziali, ma contiene `.bashrc`, il nome utente `droid` e il nome delle cartelle dei progetti. I **progetti** e i token del portachiavi (`~/.local/share/keyrings`) **non** sono nel kit: copiali a parte se servono.
- La cronologia delle chat dell'account aziendale può non essere recuperabile: i file qui sono l'unica memoria affidabile.
- **Sincronizzazioni** (confermate dall'utente): JetBrains (Rider, DataGrip) usa l'account Google personale, lo stesso di Drive; VS Code usa un account Microsoft (Live) personale; Chrome usa l'account Google personale. Nessuna dipende dall'account aziendale.
- **GitHub Copilot**: l'accesso aziendale termina il 31/12/2026, quando l'utente lascia l'azienda. L'utente passerà al proprio account GitHub personale con un piano Copilot Pro+ o Max (scelta non ancora fatta). L'unica cosa che si perde con il cambio di account sono le **conversazioni di queste sessioni**: per questo esiste questo file.

## 8. Comandi di controllo rapidi (nel terminale di XFCE)

```
echo $DISPLAY $GDK_BACKEND          # deve stampare :5 x11
dotnet --info                       # SDK in /home/droid/.dotnet
timedatectl                         # Time zone: Europe/Rome
xmodmap -pm                         # ISO_Level3_Shift su mod5
dbus-send --session --print-reply --dest=org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus.ListNames | grep -i secret
```

L'ultimo deve stampare `org.freedesktop.secrets`.
