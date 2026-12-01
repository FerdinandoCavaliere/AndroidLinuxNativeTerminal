# Riepilogo sessione – VM Linux su tablet Android (da portare sul PC personale)

> **Documento storico (prima sessione).** Lo stato aggiornato, con tutto quello fatto dopo, è in `07-ripartenza-account-personale.md`. Alcune voci "da fare" qui sotto sono già completate.

Documento di passaggio, per riprendere il lavoro in un'altra sessione. Contiene solo cose avvenute in questa sessione, senza dati personali o credenziali.

## Obiettivo

Avere sul tablet Samsung, nell'app **Terminale** di Android (VM Debian 13 "trixie" arm64, utente `droid`, 4 GB di RAM), un ambiente di sviluppo .NET con desktop completo (XFCE), browser, VS Code e JetBrains Rider. L'ambiente va poi ricreato da capo, se si disattivano le opzioni sviluppatore, quindi si scrivono guide Markdown.

Ci si collega alla tastiera del portatile con scrcpy: `.\scrcpy.exe --mouse=uhid --keyboard=uhid --no-video` (tastiera ISO italiana).

## Stato attuale: tutto funziona

- XFCE a schermo intero, nitido, con l'app Terminale in modalità **metà** (output Weston 1480x924).
- Firefox ESR, VS Code, .NET SDK (`~/.dotnet`) e Rider (`~/opt/rider`) installati e funzionanti.
- Tastiera italiana completa, comprese `[ ] { }` e `< >`.
- Il cestino sul desktop funziona dopo l'installazione di `gvfs`.
- Le prestazioni sono molto buone (più reattivo del PC aziendale, secondo l'utente).

## Guide già scritte

Nella stessa cartella di questo file:

1. `01-terminale-android-xfce.md`: abilitazione del terminale, pacchetti, XFCE, script `start-xfce.sh`, tastiera italiana, problemi e backup.
2. `02-dotnet-vscode.md`: .NET SDK con `dotnet-install.sh`, VS Code da `.deb`, chiave Microsoft per `apt`.
3. `03-rider.md`: Rider (download, MD5, estrazione, avvio).

**Attenzione:** questi file stanno in una cartella temporanea del PC di lavoro (`C:\Users\...\.copilot\chats\<id>\`). Vanno copiati su un supporto personale prima di cancellare la sessione.

## Cose chiave da ricordare

**Avvio di XFCE (procedura che funziona):** dal terminale normale `DISPLAY=:0 xterm &`, poi schermo intero dell'app, poi in xterm `~/start-xfce.sh`. Lanciare lo script dal terminale normale e poi passare a schermo intero non funziona (XFCE compare come finestra spostata).

**Script `start-xfce.sh`** (modalità metà):
```
pkill -f startxfce4; pkill -f "Xwayland :5"; sleep 2
WAYLAND_DISPLAY=wayland-1 Xwayland :5 -geometry 1480x924 -noreset &
sleep 2
unset WAYLAND_DISPLAY
export GDK_BACKEND=x11 XDG_SESSION_TYPE=x11 DISPLAY=:5
dbus-launch startxfce4 > ~/xfce.log 2>&1
```
- Xwayland `:5` separato, perché lo Xwayland di Weston (`:0`) conflitta con `xfwm4`.
- `unset WAYLAND_DISPLAY` è indispensabile: altrimenti pannello e desktop si collegano direttamente a Weston (senza `layer-shell`) e lo schermo resta nero.
- `-geometry` deve essere uguale alla dimensione dell'output (misurata con `WAYLAND_DISPLAY=wayland-1 wayland-info | grep -B2 current`, a schermo intero).
- `pkill -f "Xwayland :5"`: mai `pkill Xwayland`, che chiude anche quello di Weston e con lui xterm.

**Tastiera (la parte più lunga):**
- `~/.config/weston.ini` con `[keyboard]`, `keymap_layout=itfix` e `keymap_options=lv3:ralt_switch` è **necessario** (verificato togliendolo). `itfix` è il nostro layout in `~/.config/xkb/symbols/itfix`.
- Il tasto `<>` della tastiera ISO non arriva alla VM. Soluzione: `<` e `>` su `AltGr` + `\` e `Shift` + `AltGr` + `\`, definiti nel layout `itfix`.
- Con `itfix` **non servono più** `xkbcomp`, `tastiera.xkb` e `xmodmap` (verificato): AltGr arriva già come `Mod5`, e i caratteri escono giusti anche in Rider.
- Procedura completa nella Guida 1, sezione 6.

**Altri problemi risolti:**
- `curl` va in *segmentation fault* su questa VM: usare `wget`.
- Un download di Rider risultava corrotto pur con la dimensione giusta: verificare sempre `md5sum` e `gzip -t`.
- `apt update` dava `Missing key EB3E94ADBE1229CF` per il repository di VS Code: risolto scaricando la chiave in un file (`wget -O /tmp/microsoft.asc ...`) e convertendola con `gpg --dearmor --yes`. Con la pipe `wget -qO- | gpg` non funzionava.
- `xev` si riempie di righe: scrivere l'output su file e usare `timeout 20 xev -event keyboard > ~/xev.txt`.

## File da salvare fuori dalla VM prima di cancellarla

`~/.bashrc`, `~/start-xfce.sh`, `~/.config/weston.ini` (con `itfix`), `~/.config/xkb`, `~/opt/rider/bin/rider64.vmoptions`, la lista `apt-mark showmanual` e i progetti. Il backup si fa con il kit (Guida 6).

## Cose ancora da fare

1. Guida di **backup e ripristino** della VM, con uno script unico che rifaccia l'installazione.
2. Verificare nella tabella dei caratteri della Guida 1 le combinazioni `]`, `}` e `~`, che non abbiamo provato una per una.
3. Valutare se, ora che `weston.ini` imposta il layout, servano ancora `setxkbmap` e `xmodmap` nella procedura della tastiera (non testato).
4. Lanciatore di Rider nel menu di XFCE (con `DOTNET_ROOT` e `PATH` impostati).
5. Verificare se si può avviare XFCE senza passare da xterm (finora non funziona).
6. Estensione C# per VS Code: C# Dev Kit verificato (colori, Actions, C# Project Details); resta da provare `F5`.
7. Impostazioni di XFCE da rifinire: DPI (110 in modalità metà), dimensione del pannello.

## Punto di ripartenza (fine seconda sessione)

Aggiornamento: backup e ripristino fatti con il metodo "kit" (Guida 6): file portati con Thunar in `/mnt/shared/Download/kit` e Google Drive, `kit/ripristina.sh` scritto sul PC (verificata la sintassi, **mai eseguito end-to-end**). Rider, DataGrip e il font si scaricano a mano dal browser.

Fatto in questa sessione: lanciatori `.desktop` di Rider e DataGrip, "Estrai qui" (Guida 1, sezione 7b), Guida 4 (DataGrip), layout `itfix` in Weston per `< >` in Rider (Guida 1, sezione 6, verificato).

**Problema aperto: la finestra di Rider sparisce** quando clicchi su un'altra finestra o la minimizzi, e non compare nel pannello né in `wmctrl -l`.
- Causa trovata: `~/.cache/JetBrains/Rider*/log/idea.log` dice `toolkit: sun.awt.wl.WLToolkit`, cioè Rider gira in **Wayland nativo** (sotto Weston), non in X11 dentro XFCE.
- Prova: `-Dawt.toolkit.name=XToolkit` in `rider64.vmoptions` e `datagrip64.vmoptions` ha **risolto** entrambi (verificato). Documentato nella Guida 3, sezione 4c, e nella Guida 4, sezione 4.
- Ancora da fare: controllare VS Code dal menu (finestra normale). Dal terminale di XFCE ora si apre bene, dopo la correzione di `DISPLAY` nel `.bashrc`.
- Osservazione dell'utente (mattina dopo): lanciato **da un terminale normale** (non da XFCE), Rider mostra la finestra e la tastiera con la nuova mappa funziona benissimo. DataGrip ha lo stesso comportamento di Rider (finestra che sparisce dentro XFCE): stessa base Java (JetBrains Runtime), quindi il rimedio dovrebbe valere per entrambi. Questo conferma che il problema è il toolkit Wayland nativo contro XFCE su `:5`.
- Da verificare dopo: la tastiera `< >` in Rider con X11, e se lo stesso problema riguarda VS Code.
- Se funziona, documentarlo nella Guida 3.

Altre cose da fare: sezione "Cose ancora da fare" sopra (backup/ripristino, estensione C# di VS Code, rifiniture di XFCE) e il font Cascadia Code in `~/.local/share/fonts`.

## Prossimi step (personalizzazione, da fare)

1. Pacchetto di icone.
2. Whisker menu al posto del menu `Applications`.
3. Pannelli più curati (aspetto, dimensioni).
4. Immagine del desktop.
5. Chrome per ARM (da verificare cosa esiste per arm64: in alternativa Chromium dai repository Debian).
6. Suite **office**: ONLYOFFICE installato e verificato (si apre, veloce). Documentato nella Guida 5, sezione 5; ora è collegato al repository ufficiale e si aggiorna con `apt upgrade`. Manca la prova con un documento Word complesso.
7. Da non dimenticare: documentare ognuno nella Guida 5, aggiungere i file di configurazione al kit (`~/.config/xfce4`, icone e temi in `~/.icons`, `~/.themes`, `~/.local/share/icons`), e aggiornare `ripristina.sh` e la Guida 6.

## Test futuro: tastiere e mouse veri (Bluetooth o ricevitore USB)

Quando arriverà il kit tastiera e mouse, che potrebbe essere **Bluetooth** oppure con **ricevitore USB 2,4 GHz tramite un hub** (l'utente sta valutando l'hub: ritenuto più stabile del Bluetooth, non verificato), verificare se la tastiera e il mouse si comportano diversamente da scrcpy (`--keyboard=uhid --mouse=uhid`), dove la tastiera ISO del portatile arrivava alla VM con qualche limite (il tasto `<>` non arrivava, AltGr usciva come `Mod1`). Provare entrambe le connessioni, se possibile, perché non è detto che la VM le tratti allo stesso modo. **Esito della prova con dongle USB (30/11/2026): vedi Guida 1, sezione 6 ("Cosa è stato verificato dopo").**

Cose da provare, nell'ordine, dentro XFCE:
1. **Il tasto `<>`** (a sinistra della `Z`): arriva alla VM? Si vede con `timeout 20 xev -event keyboard > ~/xev.txt` (Guida 1, sezione 8) e cercando il keycode quando lo premi. Con `itfix` (che parte da `it(basic)`) dovrebbe dare `<` e `>` da solo, ma non è provato.
2. **AltGr**: `xmodmap -pm` deve mostrare `ISO_Level3_Shift` su `mod5` e non su `mod1`.
3. **Parentesi e tilde**: `[ ] { } ~` in xfce4-terminal, VS Code, Rider (tabella nel passo 7 della Guida 1, sezione 6).
4. **`itfix` è ancora necessario?** Provare con `keymap_layout=it` in `weston.ini` (rete di sicurezza: `~/weston.ini.bak`, e dopo la modifica va chiusa e riaperta l'app Terminale). Se funziona tutto con `it`, `itfix` non serve più.
5. **Mouse e touchpad**: la sezione `[libinput]` di `weston.ini` ha `enable-tap` e `accel-speed=0.5`, pensate per il touchpad della VM; controllare che con un mouse vero l'accelerazione vada bene.
6. **Android e il layout**: in Android, `Impostazioni > Gestione generale > Tastiera fisica` ci sarà un layout selezionato per la tastiera Bluetooth: annotare quale è, perché può influire su cosa arriva alla VM.

Aggiornare la Guida 1 (sezione 6) con l'esito.

## Come lavora l'utente (per la prossima sessione)

- Scrive in italiano e preferisce risposte brevi.
- **Non può copiare e incollare** dalla chat al terminale: i comandi vanno digitati a mano. Dare **un comando alla volta**, e dire dove lanciarlo (terminale normale di Android, xterm o terminale di XFCE).
- Vuole che le guide Markdown le scriva l'assistente, in modalità agente.
- Ha bisogno di sapere cosa è verificato e cosa no.
- I messaggi di errore li copia a mano o con screenshot.
