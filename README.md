# AndroidLinuxNativeTerminal
Guide e configurazioni per un ambiente di sviluppo completo nella VM Debian del **Terminale nativo di Android**, attivabile dalle opzioni sviluppatore.

Instructions and configurations for using a complete working environment in the native Debian terminal VM that can be activated from the developer options.

## Ambiente

| Cosa | Valore |
|---|---|
| Tablet | Samsung Galaxy Tab S11 Ultra (One UI 9, Android 17) |
| VM | Debian 13 "trixie" arm64, utente `droid`, 6 GB di RAM |
| Grafica | Weston dell'app Terminale, XFCE 4.20 su Xwayland `:5` (`llvmpipe`, software) |
| Tastiera | ISO italiana (scrcpy, dongle USB o Bluetooth), layout personalizzato `itfix` |

Installato e funzionante: XFCE personalizzato, Firefox ESR, Google Chrome, VS Code con C# Dev Kit, .NET SDK, JetBrains Rider e DataGrip, ONLYOFFICE Desktop Editors, Thunar con "Estrai qui".

Limiti noti: l'audio non funziona, la grafica accelerata non si attiva, `curl` va in segmentation fault (usare `wget`).

## Contenuto

Tutto sta in [Linux su Android in Terminale Samsung](Linux%20su%20Android%20in%20Terminale%20Samsung/).

| File | Contenuto |
|---|---|
| [07-ripartenza-account-personale.md](Linux%20su%20Android%20in%20Terminale%20Samsung/07-ripartenza-account-personale.md) | **Punto di partenza**: stato aggiornato, cose verificate, da fare |
| [01-terminale-android-xfce.md](Linux%20su%20Android%20in%20Terminale%20Samsung/01-terminale-android-xfce.md) | Abilitazione del terminale, pacchetti, XFCE, tastiera, problemi |
| [02-dotnet-vscode.md](Linux%20su%20Android%20in%20Terminale%20Samsung/02-dotnet-vscode.md) | .NET SDK, VS Code, C# Dev Kit |
| [03-rider.md](Linux%20su%20Android%20in%20Terminale%20Samsung/03-rider.md) | JetBrains Rider |
| [04-datagrip.md](Linux%20su%20Android%20in%20Terminale%20Samsung/04-datagrip.md) | JetBrains DataGrip |
| [05-personalizzazione.md](Linux%20su%20Android%20in%20Terminale%20Samsung/05-personalizzazione.md) | Font, aspetto, Chrome, ONLYOFFICE |
| [06-backup-ripristino.md](Linux%20su%20Android%20in%20Terminale%20Samsung/06-backup-ripristino.md) | Backup (il kit) e ripristino |
| [00-riepilogo-sessione.md](Linux%20su%20Android%20in%20Terminale%20Samsung/00-riepilogo-sessione.md) | Storico della prima sessione |
| [kit/](Linux%20su%20Android%20in%20Terminale%20Samsung/kit/) | File di configurazione veri della VM, `pacchetti.txt` e `ripristina.sh` |

## Avvio giornaliero di XFCE

1. Nel terminale normale dell'app: `DISPLAY=:0 xterm &`
2. Mettere l'app Terminale a schermo intero.
3. In xterm: `~/start-xfce.sh`

Lanciato da altrove, XFCE compare come finestra spostata.

## Ripristino su una VM nuova

Il kit contiene i file di configurazione e `ripristina.sh`, ma lo script non è mai stato eseguito end-to-end (verificata solo la sintassi). Rider, DataGrip e alcuni font si scaricano a mano. Vedere la Guida 6.

## Note

- Il kit non contiene credenziali. Progetti e portachiavi (`~/.local/share/keyrings`) non sono inclusi.
- Chi riprende il lavoro (persona o assistente) deve partire dal file `07` e non rifare ciò che è già verificato.
