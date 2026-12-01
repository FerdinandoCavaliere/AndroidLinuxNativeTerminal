# Guida 2 – .NET SDK e Visual Studio Code

Prerequisito: la [Guida 1](./01-terminale-android-xfce.md) (VM Debian arm64 con XFCE funzionante).

Questa guida descrive ciò che è stato fatto sul tablet: .NET SDK installato con lo script ufficiale in `~/.dotnet`, e VS Code installato da un file `.deb`.

## Indice

1. [.NET SDK](#1-net-sdk)
2. [Visual Studio Code](#2-visual-studio-code)
3. [Prova: console app](#3-prova-console-app)
4. [Aggiornare](#4-aggiornare)
5. [Problemi noti](#5-problemi-noti)

---

## 1. .NET SDK

### Installazione

Lo script ufficiale installa l'SDK nella tua home, senza `sudo`.

```
cd ~
wget https://dot.net/v1/dotnet-install.sh
chmod +x dotnet-install.sh
./dotnet-install.sh
```

Note:
- Su questa VM `curl` è andato in *segmentation fault* durante un download, quindi usa `wget`.
- Senza opzioni lo script installa l'ultima versione del canale **LTS**, che non coincide per forza con la versione più recente in assoluto. Per una versione precisa: `./dotnet-install.sh --channel 9.0` (sostituisci con il canale che ti serve).
- L'SDK finisce in `~/.dotnet`.

### Variabili d'ambiente

Aggiungi in fondo a `~/.bashrc` (con `nano ~/.bashrc`):

```
export DOTNET_ROOT=$HOME/.dotnet
export PATH=$PATH:$HOME/.dotnet
```

Salva con `Ctrl+O`, Invio, `Ctrl+X`, poi ricarica:

```
source ~/.bashrc
```

Se usi i tool globali di .NET (`dotnet tool install -g ...`), aggiungi anche `$HOME/.dotnet/tools` al `PATH`.

### Verifica

```
which dotnet
dotnet --info
```

`which dotnet` deve mostrare `/home/droid/.dotnet/dotnet`.

> Le app avviate dal menu di XFCE (per esempio Rider o VS Code) ereditano le variabili dalla sessione grafica, non sempre da `~/.bashrc`. Se un'app grafica non trova l'SDK, avviala da un terminale di XFCE, oppure indicale il percorso `/home/droid/.dotnet` nelle sue impostazioni.

### Dipendenze

Se `dotnet` si lamenta di librerie mancanti (ICU, OpenSSL), installa quelle indicate nell'errore con `sudo apt install`. Sul tablet non è stato necessario aggiungere altro oltre ai pacchetti già presenti.

## 2. Visual Studio Code

### Installazione

1. Scarica il pacchetto `.deb` per arm64 dal sito ufficiale (`code.visualstudio.com`, sezione Download, `.deb` Arm64). Da riga di comando:
   ```
   cd ~
   wget -O code.deb "https://update.code.visualstudio.com/latest/linux-deb-arm64/stable"
   ```
2. Installa:
   ```
   sudo apt install -y ./code.deb
   ```
3. Durante l'installazione compare la domanda se aggiungere il repository Microsoft per gli aggiornamenti.
   - **Sì:** `apt` aggiorna VS Code insieme al sistema. Sul tablet ha però causato un errore di firma, risolto come descritto nella sezione 5.
   - **No:** non c'è nessun errore, e VS Code si aggiorna scaricando un nuovo `.deb`.

### Avvio

Da un terminale di XFCE:

```
code
```

oppure dal menu: `Applications > Development > Visual Studio Code`.

Per aprire una cartella: `code ~/prova`.

### Estensioni per C#

> **Stato: verificato sul tablet** con **C# Dev Kit** (installato dall'Extensions view). Aprendo `~/prova` con `code ~/prova` dal terminale di XFCE: il codice è colorato, compare la lampadina con le *Actions* vicino al codice e nel pannello di sinistra c'è la voce **C# Project Details**.

Nelle versioni recenti il Dev Kit non mostra più il *Solution Explorer* con la soluzione, ma le cartelle del progetto: è normale.

Non verificato: avvio e debug con `F5` (stampa di `Hello, World!`), e il comportamento con progetti più grandi o con più progetti in una soluzione.

## 3. Prova: console app

```
dotnet new console -o ~/prova
cd ~/prova
dotnet run
```

Deve stampare `Hello, World!`. Poi `code ~/prova` per aprirla in VS Code.

## 4. Aggiornare

**.NET:** rilancia lo script. Le versioni precedenti restano in `~/.dotnet`.

```
cd ~
./dotnet-install.sh
```

**VS Code:**
- con il repository Microsoft e la chiave a posto (sezione 5): `sudo apt update && sudo apt upgrade`;
- senza repository: scarica di nuovo il `.deb` come nella sezione 2 e reinstalla con `sudo apt install -y ./code.deb`.

## 5. Problemi noti

### `apt update`: `Missing key EB3E94ADBE1229CF`

```
Err: https://packages.microsoft.com/repos/code stable InRelease
  Sub-process /usr/bin/sqv returned an error code (1), error message is: Missing key EB3E94ADBE1229CF, which is needed to verify signature.
```

Il repository di VS Code, aggiunto dal `.deb`, non riesce a verificare la firma perché manca la chiave. Gli altri repository funzionano, quindi installare pacchetti non è bloccato.

**Soluzione verificata sul tablet:** installare a mano la chiave, scaricandola prima in un file.

1. Controlla il file del repository:
   ```
   cat /etc/apt/sources.list.d/vscode.sources
   ```
   Deve contenere (su questa VM `Architectures` è solo `arm64`):
   ```
   Types: deb
   URIs: https://packages.microsoft.com/repos/code
   Suites: stable
   Components: main
   Architectures: arm64
   Signed-By: /usr/share/keyrings/microsoft.gpg
   ```
2. Scarica la chiave in un file e controllala:
   ```
   sudo apt install -y wget gpg
   wget -O /tmp/microsoft.asc https://packages.microsoft.com/keys/microsoft.asc
   head -c 120 /tmp/microsoft.asc
   ```
   Deve iniziare con `-----BEGIN PGP PUBLIC KEY BLOCK-----`.
3. Convertila e installala:
   ```
   sudo gpg --dearmor --yes -o /usr/share/keyrings/microsoft.gpg /tmp/microsoft.asc
   ls -l /usr/share/keyrings/microsoft.gpg
   ```
4. Prova:
   ```
   sudo apt update
   ```
   L'errore su `packages.microsoft.com` non deve più comparire.

Il comando unico `wget -qO- ... | sudo gpg --dearmor -o ...`, che è quello della documentazione ufficiale, sul tablet ha dato `gpg: no valid OpenPGP data found`. Scaricare prima il file, senza `-q`, permette di vedere l'errore e ha risolto il problema.

**Alternativa**, per non avere il repository: `sudo rm /etc/apt/sources.list.d/vscode.*` (controlla il nome con `ls` prima), e aggiorna VS Code con un nuovo `.deb`.

### `dotnet: command not found`

`PATH` non aggiornato: controlla le due righe in `~/.bashrc` e lancia `source ~/.bashrc`.

### Download corrotto

Per file grandi verifica sempre l'integrità (vedi Guida 1, sezione 8).

---

Prossima guida: JetBrains Rider.
