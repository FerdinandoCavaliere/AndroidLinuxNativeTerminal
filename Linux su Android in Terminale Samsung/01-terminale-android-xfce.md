# Guida 1 – Terminale Linux su tablet Android + desktop XFCE

Ambiente di riferimento: tablet Samsung (schermo nativo 2960x1848), app **Terminale** di Android (VM Debian 13 "trixie" arm64, utente `droid`), display grafico gestito da **Weston**.

> Nota: la VM si cancella se si disattivano le opzioni sviluppatore. Prima di farlo, fai il backup descritto in fondo.

## Indice

1. [Abilitare il Terminale Linux](#1-abilitare-il-terminale-linux)
2. [Pacchetti di base](#2-pacchetti-di-base)
2b. [Fuso orario](#2b-fuso-orario)
3. [Installare XFCE](#3-installare-xfce)
3b. [Portachiavi (keyring)](#3b-portachiavi-keyring)
4. [Lo script di avvio `start-xfce.sh`](#4-lo-script-di-avvio-start-xfcesh)
5. [Avviare XFCE (procedura quotidiana)](#5-avviare-xfce-procedura-quotidiana)
6. [Configurare XFCE](#6-configurare-xfce)
7. [Browser](#7-browser)
7b. [Archivi: "Estrai qui" con il tasto destro](#7b-archivi-estrai-qui-con-il-tasto-destro)
8. [Problemi incontrati e soluzioni](#8-problemi-incontrati-e-soluzioni)
9. [Backup prima di cancellare la VM](#9-backup-prima-di-cancellare-la-vm)

---

## 1. Abilitare il Terminale Linux

I nomi esatti dei menu cambiano con la versione di Android e di One UI, quindi vanno intesi come indicazione generale.

1. **Impostazioni > Info sul telefono/tablet > Informazioni sul software**, poi tocca 7 volte **Numero build** per attivare le opzioni sviluppatore.
2. **Impostazioni > Opzioni sviluppatore**, poi attiva l'opzione dell'ambiente di sviluppo Linux (Linux development environment).
3. Apri l'app **Terminale**. Al primo avvio scarica e crea la VM Debian.
4. Nelle impostazioni dell'app Terminale c'è la scelta della dimensione dello schermo. Le due modalità usate in questa guida sono:

| Modalità app | Dimensione output Weston | Uso |
|---|---|---|
| **Metà** (consigliata da Samsung) | 1480x924 | Più fluida e leggibile, scelta finale |
| **Full** (schermo intero nativo) | 2960x1848 | Nitida, ma le app non scalano i caratteri e tutto è minuscolo |

La dimensione di `-geometry` nello script (sezione 4) deve coincidere con quella dell'output. Si misura con:

```
WAYLAND_DISPLAY=wayland-1 wayland-info | grep -B2 current
```

> Nota: fuori dallo schermo intero, l'altezza dell'output risulta diversa. Per esempio, in full era 2960x1773 contro 2960x1848 a schermo intero. Misura sempre dopo aver attivato lo schermo intero.

## 2. Pacchetti di base

```
sudo apt update
sudo apt install -y xterm mousepad wget wayland-utils
```

- `xterm` serve per avviare XFCE (vedi sezione 5).
- `wayland-utils` fornisce `wayland-info`, che serve per misurare l'output.
- `curl` è andato in *segmentation fault* durante un download, quindi per i file grandi usa `wget`.

`apt update` può dare un errore sul repository di VS Code (`Missing key EB3E94ADBE1229CF`). Riguarda solo quel repository, gli altri funzionano e l'installazione procede. Vedi la sezione 8.

## 2b. Fuso orario

> **Stato: verificato sul tablet.**

La VM parte con il fuso **UTC**: l'orologio del pannello e `date` mostrano un'ora in meno in inverno (due in estate) rispetto all'Italia. Si controlla con:

```
timedatectl
```

La riga `Time zone` dice `Etc/UTC`. Per impostare l'Italia:

```
sudo timedatectl set-timezone Europe/Rome
```

Poi `date` deve mostrare l'ora giusta, con `CET` (o `CEST` d'estate: `Europe/Rome` gestisce da solo l'ora legale). L'orologio del pannello si aggiorna da solo dopo qualche istante. Il fuso resta anche dopo i riavvii della VM.

## 3. Installare XFCE

Dopo `apt update`, il pacchetto `xfce4` (versione 4.20.1) è disponibile. Installa la versione leggera, senza pacchetti consigliati:

```
sudo apt install -y --no-install-recommends xfce4 xfce4-terminal dbus-x11 xwayland x11-xserver-utils wayland-utils
```

Se `xfce4` non risulta, controlla con `apt-cache policy xfce4`. Il metapacchetto `task-xfce-desktop` è molto più pesante, evitalo con 4 GB di RAM.

Per il **cestino** (icona sul desktop e spostamento dei file in Thunar) serve `gvfs`, che con `--no-install-recommends` non viene installato:

```
sudo apt install -y gvfs
```

Senza questo pacchetto l'icona Trash non compare. Dopo l'installazione chiudi e riapri Thunar, oppure rifai il login in XFCE.

## 3b. Portachiavi (keyring)

> **Stato: verificato sul tablet.** Dopo il riavvio di XFCE il servizio è attivo senza comandi a mano e VS Code non mostra più l'errore.

#### Il problema

Al primo avvio, VS Code mostra:

```
You're running in a GNOME environment but the OS keyring is not available for encryption.
Ensure you have gnome-keyring or another libsecret compatible implementation installed and running.
```

Gli editor usano il portachiavi di sistema per salvare i login (GitHub, Microsoft, sincronizzazione delle impostazioni). Con `--no-install-recommends` non c'è. Il problema riguarda anche Rider e DataGrip.

#### Installazione

```
sudo apt install -y gnome-keyring libsecret-1-0
```

#### Avvio automatico

Installare il pacchetto non basta. Un demone `gnome-keyring-daemon` parte già da solo, ma su un bus D-Bus diverso da quello della sessione XFCE (`:5`), quindi le applicazioni non lo vedono. Lo si controlla con:

```
pgrep -af gnome-keyring
dbus-send --session --print-reply --dest=org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus.ListNames | grep -i secret
```

Il primo mostra il processo, il secondo **non stampa nulla**: il servizio `org.freedesktop.secrets` non è sul nostro bus.

Soluzione: una voce di **avvio automatico** di XFCE. Il file va in `~/.config/autostart/` (parte da solo a ogni accesso, non compare nel menu e non va cliccato). `--replace` sostituisce il demone sul bus sbagliato.

```
mkdir -p ~/.config/autostart
mousepad ~/.config/autostart/keyring.desktop
```

Contenuto:

```
[Desktop Entry]
Type=Application
Name=Portachiavi (secrets)
Exec=gnome-keyring-daemon --replace --start --components=secrets,pkcs11
Terminal=false
```

Compare in `Settings > Session and Startup > Application Autostart` come "Portachiavi (secrets)".

#### Prova

1. `Log Out` e riavvia XFCE (Guida 1, sezione 5).
2. **Prima di aprire VS Code**, controlla:
   ```
   dbus-send --session --print-reply --dest=org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus.ListNames | grep -i secret
   ```
   Deve stampare `string "org.freedesktop.secrets"`.
3. Apri VS Code: nessun errore.

#### Password del portachiavi

Al primo uso compare una finestra che chiede la password di un nuovo portachiavi. Scelta fatta: **password vuota** (Invio, e accetta l'avviso). In questo modo si apre da solo, ma i token restano salvati in chiaro in `~/.local/share/keyrings`: per una VM personale è un rischio basso. Con una password vera i token sono cifrati, ma va digitata a ogni avvio di XFCE.

#### Note

- Verificato: l'impostazione `xfconf-query -c xfce4-session -p /compat/LaunchGNOME -n -t bool -s true` **non serve**. Messa a `false` (`xfconf-query -c xfce4-session -p /compat/LaunchGNOME -s false`) e riavviato XFCE, `org.freedesktop.secrets` è comunque sul bus e VS Code non mostra errori: il portachiavi parte grazie alla voce in `~/.config/autostart`. Su una VM nuova non va impostata.
- Se l'errore ricompare dopo un riavvio, controlla che il file `keyring.desktop` esista e rilancia il comando `dbus-send` qui sopra.

## 4. Lo script di avvio `start-xfce.sh`

Perché serve: l'app Terminale usa Weston, il cui Xwayland integrato (`:0`) conflitta con il window manager `xfwm4`. XFCE gira quindi su un **Xwayland separato (`:5`)**.

Punti chiave:
- `WAYLAND_DISPLAY` serve solo a Xwayland per collegarsi a Weston. Subito dopo va tolta con `unset`, altrimenti pannello e desktop di XFCE si collegano direttamente a Weston, che non supporta i protocolli necessari (`layer-shell`), e lo schermo resta nero.
- `-geometry` deve essere uguale alla dimensione dell'output. Con `-fullscreen` Xwayland è partito a 640x480.
- `pkill -f "Xwayland :5"` chiude solo il nostro Xwayland. Un semplice `pkill Xwayland` chiuderebbe anche quello di Weston e con lui xterm.

Crea il file con nano (non serve copiare e incollare, basta digitare):

```
nano ~/start-xfce.sh
```

Contenuto (modalità **metà**, 1480x924):

```
pkill -f startxfce4; pkill -f "Xwayland :5"; sleep 2
WAYLAND_DISPLAY=wayland-1 Xwayland :5 -geometry 1480x924 -noreset &
sleep 2
unset WAYLAND_DISPLAY
export GDK_BACKEND=x11 XDG_SESSION_TYPE=x11 DISPLAY=:5
dbus-launch startxfce4 > ~/xfce.log 2>&1
```

La tastiera non si imposta in questo script: la gestisce Weston con il layout `itfix` (sezione 6, "Rider e `< >`"). Nelle versioni precedenti dello script c'era una riga `(sleep 10; xkbcomp /home/droid/tastiera.xkb :5) &` che caricava una mappa modificata a mano: con `itfix` **non serve più** (verificato, vedi sezione 6) e si può togliere.

Per la modalità full sostituisci `1480x924` con `2960x1848`.

Salva con `Ctrl+O`, Invio, poi esci con `Ctrl+X`. Poi:

```
chmod +x ~/start-xfce.sh
cat ~/start-xfce.sh
```

Le virgolette stanno solo nella prima riga (`pkill -f "Xwayland :5"`), perché devono tenere insieme la stringa da cercare. Nella riga di Xwayland `:5` è un argomento a parte e le virgolette non vanno messe.

## 5. Avviare XFCE (procedura quotidiana)

Lo script va lanciato **da xterm, a schermo intero**. Lanciato dal terminale normale e poi passando a schermo intero, XFCE compare come una finestra spostata e tagliata, perché Xwayland parte mentre l'output è ancora piccolo.

1. Imposta nelle opzioni dell'app Terminale la modalità (metà o full) che corrisponde alla geometry dello script.
2. Dal terminale normale apri xterm:
   ```
   DISPLAY=:0 xterm &
   ```
3. Tocca l'icona di **schermo intero** dell'app Terminale. Da lì non puoi tornare al terminale normale, per questo prima serve xterm.
4. In xterm:
   ```
   ~/start-xfce.sh
   ```
5. Dopo qualche secondo compare XFCE.

Alias comodo per il punto 2:

```
echo "alias gx='DISPLAY=:0 xterm &'" >> ~/.bashrc
source ~/.bashrc
```

Per chiudere XFCE, dal suo terminale:

```
pkill -f "Xwayland :5"
```

Se restano processi attivi, prima di rilanciare:

```
pkill xfce4-panel; pkill xfsettingsd; pkill xfdesktop; pkill xfconfd
```

## 6. Configurare XFCE

Da `xfce4-terminal` dentro XFCE.

**DPI** (testo più grande o più piccolo):

```
xfconf-query -c xsettings -p /Xft/DPI -n -t int -s 110
```

- Modalità metà: 96–130, partendo da 110.
- Modalità full: valori più alti, per esempio 168.

**Cestino sul desktop**: serve prima `gvfs` (sezione 3). Poi `Settings > Desktop > Icons`, e spunta **Trash** tra le icone predefinite.

**Tastiera italiana**: vedi la sezione seguente, "Tastiera italiana con scrcpy".

**Pannello più grande**: clic destro sul pannello, `Panel > Panel Preferences`, poi aumenta *Row size*.

### Programmi lanciati dal terminale di XFCE: `DISPLAY` sbagliato

> **Stato: verificato sul tablet.**

#### Sintomo

Le app avviate dal menu `Applications` funzionano bene. Quelle avviate **dal terminale di XFCE** (`mousepad`, `code`, `rider`…) si aprono a schermo intero, coprono anche i pannelli e spariscono se clicchi altrove: sono finestre di Weston, non di XFCE. Nel terminale, `echo $DISPLAY` stampa `:0` (Weston) invece di `:5` (XFCE), e `GDK_BACKEND` è vuoto.

#### Causa

xfce4-terminal avvia una **shell di login** (`ps -o args= -p $$` stampa `-bash`). Ad ogni shell di login, lo script di sistema `/etc/profile.d/activate_display.sh` della VM esegue `/usr/local/bin/enable_display`, che avvia una sessione con `XDG_SESSION_TYPE=wayland` e poi fa `export DISPLAY=:0`. Il programma padre aveva `DISPLAY=:5` e `GDK_BACKEND=x11` giusti: li cambia la shell dopo. Le app dal menu non passano da lì.

Come l'abbiamo trovato, utile se si ripresenta:

```
env DISPLAY=:5 GDK_BACKEND=x11 bash -lxic exit 2> ~/trace.txt >/dev/null
grep -n -B12 "DISPLAY=:0" ~/trace.txt | cut -c1-150
rm ~/trace.txt
```

Il primo comando esegue una shell di login con il tracciamento (`-x`): le righe `+++ export DISPLAY=:0` e quelle prima indicano il file responsabile.

#### Soluzione

Non si tocca lo script di sistema. Si corregge `~/.bashrc`, che viene letto **dopo**. In XFCE `XDG_SESSION_TYPE` resta `x11`, fuori da XFCE no: si usa questo come condizione.

```
mousepad ~/.bashrc
```

Aggiungi **in fondo**:

```
if [ "$XDG_SESSION_TYPE" = x11 ]; then
    export DISPLAY=:5 GDK_BACKEND=x11
fi
```

Apri un **nuovo** terminale (quelli già aperti non cambiano) e controlla:

```
echo $DISPLAY $GDK_BACKEND
```

Deve stampare `:5 x11`. Poi `mousepad` dal terminale si apre come finestra normale.

Note:
- `:5` è il display di XFCE nello script `start-xfce.sh`: se lo cambi lì, cambialo anche qui.
- Fuori da XFCE (terminale normale dell'app, xterm) la condizione non scatta e tutto resta com'era.
- **Questa correzione riguarda XFCE.** Il sintomo (app che si aprono a schermo intero e spariscono, come Mousepad o VS Code dal terminale) nasce perché una finestra su `:0` (Weston) resta fuori dal controllo di XFCE, che è a schermo intero su `:5`. Senza XFCE (terminale normale) la condizione non scatta (verificato: `XDG_SESSION_TYPE` è vuota lì) e le applicazioni vanno direttamente su Weston: Rider e Mousepad funzionano così, tilde compresa (Guida 3, sezione 4c).
- Non verificato: se con questa correzione `-Dawt.toolkit.name=XToolkit` (Guida 3 sezione 4c) serve ancora per Rider e DataGrip lanciati dal terminale. Dal menu serve.
- Il vecchio sospetto sui comandi `xmodmap` e `xkbcomp` sul display sbagliato (`DISPLAY=:0`) dipendeva da questo.

### Tastiera italiana con scrcpy

Situazione di partenza: tastiera ISO italiana del portatile, usata con `scrcpy.exe --mouse=uhid --keyboard=uhid --no-video`. Nel terminale di Android tutti i caratteri sono corretti, ma in XFCE (Xwayland) la mappa di partenza è americana e mancano `[`, `{`, `<` e `>`.

> **Procedura da seguire oggi (verificata):** per una VM nuova basta creare il layout `itfix` e mettere `keymap_layout=itfix` in `weston.ini`: vedi la sezione "Rider e `< >`: layout personalizzato in Weston", più sotto. **I passi 1-7 che seguono (`setxkbmap`, `xmodmap`, `xkbcomp`, `tastiera.xkb`) sono la storia di come ci siamo arrivati e non servono più**: togliendo la riga `xkbcomp` dallo script, `<`, `>`, `[`, `]`, `{`, `}` e `~` escono correttamente in xfce4-terminal, VS Code e Rider, e AltGr risulta su `Mod5`.

Cosa si è scoperto:
- Il tasto `<>` (a sinistra della `Z`) **non arriva** alla VM: `xev` non mostra nessun keycode. Va quindi aggirato.
- L'AltGr arriva come `Alt_R` sul keycode 108, ma con lo stato `Mod1` (Alt) invece di `Mod5`. Per questo programmi come VS Code vedono `Alt` + tasto e non scrivono il carattere.
- Il layout va impostato **anche in Weston**, con `~/.config/weston.ini` (passo 0 qui sotto). Provato: togliendo la sezione `[keyboard]`, dopo aver riavviato l'app Terminale, le parentesi e i tasti rimappati non compaiono più, anche se `tastiera.xkb` viene caricato dallo script. La spiegazione probabile, non verificata, è che Xwayland risincronizzi la mappa con quella di Weston e sovrascriva quella caricata a mano.

Procedura che ha funzionato. I passi 1-7 vanno fatti nel terminale di XFCE, un comando alla volta.

0. **Layout in Weston** (obbligatorio). Dal terminale normale di Android, prima di avviare XFCE:
   ```
   nano ~/.config/weston.ini
   ```
   In fondo al file, dopo una riga vuota, aggiungi:
   ```
   [keyboard]
   keymap_layout=it
   keymap_options=lv3:ralt_switch
   ```
   Salva con `Ctrl+O`, Invio, `Ctrl+X`. Poi **chiudi e riapri l'app Terminale**, perché Weston legge il file solo all'avvio. Lascia intatte le altre sezioni del file (per esempio `[output]`).

1. Layout italiano e AltGr:
   ```
   setxkbmap it -option lv3:ralt_switch
   ```
2. AltGr da `Mod1` a `Mod5`:
   ```
   xmodmap -e "remove mod1 = ISO_Level3_Shift" -e "add mod5 = ISO_Level3_Shift"
   ```
   Ora `AltGr` + `è` dà `[`, e con Shift `{`, anche in VS Code.
3. Esporta la mappa di X:
   ```
   xkbcomp :5 k.xkb
   ```
   Gli avvisi su geometry sono normali.
4. Trova le righe del tasto `\`:
   ```
   grep -n notsign k.xkb
   ```
   Escono due righe: una è il tasto `6`, l'altra è `backslash, bar, notsign, brokenbar`. Annota il numero della seconda (nel nostro caso 1315, ma può cambiare).
5. Sostituisci i due simboli solo su quella riga, usando il numero giusto:
   ```
   sed -i '1315s/notsign/less/; 1315s/brokenbar/greater/' k.xkb
   ```
6. Ricarica:
   ```
   xkbcomp k.xkb :5
   ```
   Ora `AltGr` + `\` dà `<` e `Shift` + `AltGr` + `\` dà `>`. `\` e `|` restano come prima.
7. Salva la mappa:
   ```
   mv k.xkb tastiera.xkb
   ```
   La riga `(sleep 10; xkbcomp /home/droid/tastiera.xkb :5) &` dello script di avvio la ricarica a ogni avvio. Se i caratteri non funzionano subito dopo l'avvio, aumenta `sleep 10` a `sleep 20`.

Provato e non funzionante: `xmodmap -e "keycode 49 = backslash bar less greater"`, con o senza altre colonne, non modifica il livello AltGr su questa mappa.

Caratteri ottenuti alla fine, sulla tastiera ISO italiana del portatile:

| Carattere | Combinazione |
|---|---|
| `[` | `AltGr` + `è` |
| `{` | `Shift` + `AltGr` + `è` |
| `]` | `AltGr` + `+` |
| `}` | `Shift` + `AltGr` + `+` |
| `<` | `AltGr` + `\` (tasto a sinistra dell'1) |
| `>` | `Shift` + `AltGr` + `\` |
| `\` | `\` |
| `\|` | `Shift` + `\` |
| `~` | `AltGr` + `ì` |

Le quattro parentesi `[ ] { }` funzionano grazie al passo 2 (AltGr spostato da `Mod1` a `Mod5`), che le rende scrivibili anche in VS Code e Rider. Senza quel passo funzionano solo in `xev` e nei terminali. `]` e `}` seguono la stessa regola di `[` e `{`, ma non le abbiamo provate una per una: verificale.

I simboli `< >` su `AltGr` + `\` sono la soluzione scelta. Spostarli sui tasti della virgola e del punto non è stato fatto, perché hanno già un altro uso.

### Rider e `< >`: layout personalizzato in Weston (soluzione verificata)

> **Stato: verificato sul tablet.** Dopo questa procedura `AltGr` + `\` e `Shift` + `AltGr` + `\` danno `<` e `>` in xfce4-terminal, VS Code e Rider.

#### Il problema

Con la procedura dei passi 0-7 qui sopra, `<` e `>` funzionavano nei terminali e in VS Code, ma in **Rider** (basato su Java) `AltGr` + `\` scriveva due simboli strani: `¬` (linea orizzontale con un trattino verticale a destra) e `¦` (barra verticale spezzata a metà). Sono i simboli che il layout italiano standard assegna a quel tasto: cioè Rider non vedeva la nostra modifica.

#### Cosa è stato provato (e non ha funzionato)

Serve saperlo per non ripetere le stesse prove:

| Prova | Risultato |
|---|---|
| Riavviare Rider dopo aver caricato `tastiera.xkb` | Stessi simboli `¬` `¦` |
| `xmodmap -e "keycode 49 = backslash bar backslash bar less greater"` | La mappa classica di X cambia, Rider no |
| Opzione `-Dcom.sun.awt.use.national.layouts=true` in `rider64.vmoptions` | Nessun effetto |
| Controllare la mappa XKB viva con `xkbcomp :5 - 2>/dev/null \| grep -A8 "key <TLDE>"` | Era **corretta** (`backslash, bar, less, greater`): il server X era a posto |
| Mettere `< >` sul tasto `\` senza AltGr (`xmodmap -e "keycode 49 = less greater"`) | Rider scriveva ancora `\` e `\|` |
| Controllare su che display gira Rider (`cat /proc/<PID>/environ`) | `DISPLAY=:5.0` e `GDK_BACKEND=x11`: il display era giusto |

Conclusione: Rider **ignora qualunque modifica fatta alla tastiera dopo l'avvio di Weston** (con `xkbcomp` o `xmodmap`) e usa il layout che Weston gli passa. Va quindi corretto Weston stesso.

#### La soluzione: un layout personalizzato `itfix`

Si crea un layout derivato dall'italiano, con `< >` sul tasto `\`, e si dice a Weston di usare quello. Il codice del tasto `\` è `<TLDE>` (keycode 49 nella nostra VM).

**Passo 1. Crea il file del layout.** Va nella cartella dei layout personali di `xkbcommon`, con il nome `itfix` (senza estensione). In un terminale di XFCE:

```
mkdir -p ~/.config/xkb/symbols
mousepad ~/.config/xkb/symbols/itfix
```

Contenuto del file (**attenzione ai `;`**: senza, `xkbcli` dà `syntax error`; è successo davvero):

```
default partial alphanumeric_keys
xkb_symbols "basic" {
    include "it(basic)"
    name[Group1]= "Italian (angle brackets)";
    key <TLDE> { [ backslash, bar, less, greater ] };
};
```

Cosa significa:
- `include "it(basic)"` parte dal layout italiano standard;
- `key <TLDE>` ridefinisce solo il tasto `\`: livello 1 `\`, livello 2 `|` (con Shift), livello 3 `<` (con AltGr), livello 4 `>` (con Shift + AltGr).

**Passo 2. Installa lo strumento di controllo e verifica il layout**, senza toccare ancora Weston:

```
sudo apt install -y libxkbcommon-tools
xkbcli compile-keymap --layout itfix --options lv3:ralt_switch | grep -A6 "key <TLDE>"
```

Deve stampare qualcosa come:

```
key <TLDE>  { [ backslash, bar, less, greater ] };
```

(le righe dopo sono altri tasti e non ti interessano). Se invece vedi:

```
xkbcommon: ERROR: [XKB-769] itfix:5:9: syntax error
xkbcommon: ERROR: [XKB-661] Couldn't process include statement for 'itfix'
```

manca un `;` nella riga indicata (`itfix:5:9` = riga 5, colonna 9): correggi il file e riprova.

**Passo 3. Backup di `weston.ini`.** Importante: se il layout è sbagliato, la tastiera in XFCE non funziona più.

```
cp ~/.config/weston.ini ~/weston.ini.bak
```

**Passo 4. Modifica `weston.ini`:**

```
mousepad ~/.config/weston.ini
```

Nella sezione `[keyboard]` cambia **solo** la riga `keymap_layout`:

```
[keyboard]
keymap_layout=itfix
keymap_options=lv3:ralt_switch
```

Le altre sezioni (per esempio `[output]`) restano intatte.

**Passo 5. Riavvia Weston.** Chiudi del tutto l'app **Terminale** di Android e riaprila: Weston legge `weston.ini` solo all'avvio.

**Passo 6. Avvia XFCE** con la procedura solita (Guida 1, sezione 5: `DISPLAY=:0 xterm &`, schermo intero, `~/start-xfce.sh`).

**Passo 7. Prova.** In xfce4-terminal, poi in VS Code e in Rider:

| Combinazione | Deve dare |
|---|---|
| `AltGr` + `\` | `<` |
| `Shift` + `AltGr` + `\` | `>` |
| `\` | `\` |
| `Shift` + `\` | `\|` |
| `AltGr` + `è`, `Shift` + `AltGr` + `è` | `[`, `{` |
| `AltGr` + `+`, `Shift` + `AltGr` + `+` | `]`, `}` |

#### Se la tastiera non funziona più dopo il riavvio

1. Usa la **tastiera a schermo di Android** (non dipende da Weston).
2. Ripristina il backup:
   ```
   cp ~/weston.ini.bak ~/.config/weston.ini
   ```
3. Chiudi e riapri l'app Terminale.

#### Cosa è stato verificato dopo

- **`xkbcomp` e `tastiera.xkb` non servono più** con `itfix`. Prova: riga `(sleep 10; xkbcomp ... :5) &` commentata in `start-xfce.sh`, riavvio di XFCE. Risultato: i caratteri della tabella del passo 7 sono corretti in xfce4-terminal, VS Code e Rider, e `xmodmap -pm` mostra `ISO_Level3_Shift` su `mod5` (su `mod1` restano solo `Alt_L` e `Meta_L`).
- **Neanche `xmodmap` serve**: con `keymap_options=lv3:ralt_switch` in `weston.ini` AltGr arriva già come `Mod5`.
- **Bluetooth** (30/11/2026): stesso comportamento del dongle USB e di scrcpy (il tasto `<>` fisico non arriva alla VM). Quindi la connessione della tastiera non cambia il risultato e `itfix` serve con tutti e tre i modi.
- **Tastiera fisica con dongle USB** (30/11/2026, tastiera e mouse collegati al tablet con ricevitore USB): si comporta esattamente come con scrcpy. In XFCE `xev` mostra che `AltGr` + `ì` arriva come `asciitilde` (keycode 21) e `AltGr` + `\` come `less` (keycode 49), cioè `itfix` funziona. Il **tasto `<>` fisico non arriva**: né `xev` né `evtest` (sul dispositivo `event1`, `Crosvm Virtio Keyboard`) mostrano alcun evento, nemmeno `KEY_102ND`, mentre `KEY_Z` e `KEY_C` arrivano. `evtest` legge il kernel della VM, sotto Weston e il layout, quindi **il tasto si perde prima**: in Android o nel collegamento con la VM. Non è stato verificato dove, né se dipenda dal layout della tastiera fisica scelto in Android. Conseguenza: **`itfix` serve ancora**, perché con il layout `it` standard non c'è alcun modo di scrivere `<` e `>`. Non provato: `keymap_layout=it`.
  - **Dove si perde il tasto** (30/11/2026): nelle **app Android** e nel **terminale normale** dell'app Terminale lo stesso tasto `<>` fisico funziona, e anche `[ ] { }` (la tilde no, con la combinazione provata: nel layout italiano di Android potrebbe essere un'altra). Quindi Android riceve il tasto e non arriva solo alla VM. Ipotesi, non verificata: l'app Terminale traduce i tasti di Android in codici per la VM e per questo tasto non ha una corrispondenza.
  - **In xterm** (Weston) escono `[ ] { }` e `~`, e anche `<` e `>` con `AltGr` + `\` e `Shift` + `AltGr` + `\`: `itfix` funziona anche lì.

#### Note utili

- Nel **terminale normale** dell'app Terminale (quello fuori da XFCE) la tastiera dipende da Android, non da Weston: lì `AltGr` + `\` non stampa nulla e **la tilde non funziona**, ed è normale. Per scrivere un percorso si usa `$HOME` al posto di `~`. Le applicazioni lanciate da lì su Weston ricevono invece i tasti giusti: verificato con `xev` su `:0` (`AltGr` + `ì` arriva come `asciitilde`) e con Mousepad. La prova va fatta dentro un'applicazione grafica, non in quel terminale.
- **Tastiera virtuale di Android dentro XFCE** (21/11/2026): lettere e numeri escono giusti, la punteggiatura no. Provata in Mousepad premendo `- / ; = ' [ ] \ ,`: compare `'-òìàè+ù,`. È esattamente la mappa di una tastiera **americana (US)** letta con il layout italiano `itfix`: la tastiera virtuale manda tasti US, anche se è impostata su "Italiano" in Android. Con la tastiera del portatile via scrcpy e con `itfix` tutto è corretto. Non esiste (ancora) una soluzione per usare entrambe: non è stato provato un secondo layout in Weston. Per la tastiera virtuale, i caratteri corretti vanno cercati con la mappa US (per esempio il tasto `;` scrive `ò`).
- `xmodmap` e `xkbcomp` senza indicare il display agiscono su `$DISPLAY`, che in un terminale può essere `:0` (Weston) e non `:5` (XFCE). Per XFCE usa `DISPLAY=:5 xmodmap ...` e `xkbcomp ... :5`.
- Per vedere il display di XFCE: `pgrep -af Xwayland` mostra due processi, `:0` (Weston) e `:5` (XFCE).
- Un tasto qualunque della mappa si vede con `DISPLAY=:5 xmodmap -pke | grep -E "keycode +49 "` (nota: `+`, perché tra `keycode` e il numero ci sono due spazi, e un `grep` con uno spazio solo non trova nulla).
- Per vedere quali processi di Rider sono in esecuzione: `pgrep -af rider | cut -c1-100`.

## 7. Browser

Con `--no-install-recommends` il browser non viene installato:

```
sudo apt install -y firefox-esr
```

Parte dal menu di XFCE (`Applications > Internet`) o da `firefox-esr` nel terminale di XFCE.

## 7b. Archivi: "Estrai qui" con il tasto destro

Con `--no-install-recommends` Thunar non ha il menu per gli archivi. Installa:

```
sudo apt install -y thunar-archive-plugin xarchiver
```

Chiudi e riapri Thunar (o `thunar -q`). Con il tasto destro su un archivio compaiono "Estrai qui" e "Estrai in...", e su file e cartelle "Crea archivio".

**Archivi grandi: cambia la cartella temporanea.** Per un `.tar.gz`, Xarchiver prima lo decomprime in un file temporaneo (`xa-tmp.decompressed`), poi estrae da quello. In Debian 13 `/tmp` è in RAM e sulla VM da 4 GB era di soli 2,4 GB (`df -h /tmp`, misurato allora; con 6 GB di RAM può essere diverso, non ricontrollato): con archivi come quelli di DataGrip o Rider si riempie e l'estrazione fallisce (finestra bianca o errore). Verificato: spostare la cartella temporanea su disco risolve.

1. Chiudi Xarchiver e libera `/tmp` dai residui: `rm -rf /tmp/xa-*`.
2. Imposta la cartella temporanea su `/var/tmp` (su disco, scrivibile da tutti). Dall'interfaccia (`Edit > Preferences > Advanced > Preferred temp directory`, menu a tendina, voce **Choose...**) la modifica non è stata salvata. Funziona invece cambiare il file:
   ```
   mousepad ~/.config/xarchiver/xarchiverrc
   ```
   Metti `preferred_temp_dir=/var/tmp`, salva, e controlla:
   ```
   grep preferred ~/.config/xarchiver/xarchiverrc
   ```
   Se il file non esiste, apri e chiudi Xarchiver una volta per crearlo. Fallo con Xarchiver chiuso, perché lo riscrive all'uscita.
3. Lascia `preferred_extract_dir` com'è.

Alternativa senza interfaccia, sempre valida: `tar -xzf file.tar.gz -C ~/opt`.

## 8. Problemi incontrati e soluzioni

| Sintomo | Causa | Soluzione |
|---|---|---|
| XFCE si vede al 65% dello schermo | La finestra Xwayland (1900x1150) era più piccola dell'output nativo (2960x1848) | Imposta `-geometry` uguale all'output |
| XFCE sgranato, `xrandr` mostra 640x480 | `-fullscreen` non ha preso la dimensione dell'output | Usa `-geometry LxA` |
| Schermo nero dopo che compaiono i pannelli | `WAYLAND_DISPLAY` ancora impostata: i componenti XFCE si collegano a Weston, senza `layer-shell` | `unset WAYLAND_DISPLAY` e `GDK_BACKEND=x11` nello script |
| xterm si chiude lanciando lo script | `pkill Xwayland` chiude anche quello di Weston | `pkill -f "Xwayland :5"` |
| XFCE sporge dallo schermo | Geometry più grande dell'output (es. modalità "metà" con 2960x1848) | Misura l'output con `wayland-info` e adatta la geometry |
| XFCE parte come finestra spostata se lanciato dal terminale normale | Xwayland parte con l'output ancora piccolo | Lancia sempre da xterm a schermo intero |
| `apt update`: `Missing key EB3E94ADBE1229CF` | Chiave del repository VS Code assente | Non blocca il resto. Per la soluzione verificata (chiave scaricata in un file e poi convertita) vedi la Guida 2, sezione 5 |
| `curl`: *Segmentation fault* | Bug di `curl` in questa VM | Usa `wget` |
| `tar`: `invalid compressed data` su un download grosso | File corrotto durante il download, anche con dimensione giusta | Confronta `md5sum` con l'ETag del server e riscarica |
| "Estrai qui" (Xarchiver) fallisce su un archivio grande, finestra bianca | `/tmp` è in RAM (2,4 GB) e si riempie col file `xa-tmp.decompressed` | `preferred_temp_dir=/var/tmp` in `~/.config/xarchiver/xarchiverrc` (sezione 7b) |
| VS Code: "OS keyring is not available for encryption" | Nessun portachiavi sul bus D-Bus di XFCE | `gnome-keyring` e voce in `~/.config/autostart` (sezione 3b) |
| App lanciate dal terminale di XFCE a schermo intero, che spariscono | La shell di login riporta `DISPLAY` a `:0` (`/etc/profile.d/activate_display.sh`) | `export DISPLAY=:5 GDK_BACKEND=x11` in `~/.bashrc`, solo se `XDG_SESSION_TYPE=x11` (sezione 6) |

Per i download grandi la verifica corretta è:

```
md5sum nomefile
gzip -t nomefile && echo OK
```

## 9. Backup prima di cancellare la VM

Disattivare le opzioni sviluppatore cancella tutta la VM. Il backup e il ripristino sono descritti nella [Guida 6](./06-backup-ripristino.md): una cartella `kit` con i file di configurazione e lo script `ripristina.sh`, portata fuori dalla VM con Thunar (cartella `/mnt/shared/Download`, che è la cartella Download di Android) e su Google Drive.

Copia a parte, a mano, i tuoi progetti e documenti: non fanno parte del kit.
