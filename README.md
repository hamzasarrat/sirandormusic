# SirAndorMusic (iPhone)

App privata per iPhone (iOS 26+) ispirata a Wakeify (nome cambiato perché Wakeify è un'app esistente): una sveglia che ogni mattina sceglie **una canzone a caso**
da una playlist Spotify. Nessun account dell'app: solo il login Spotify per leggere le playlist.

## Come funziona

- **Sveglie** con AlarmKit (iOS 26): suonano anche col silenzioso, in Full immersione e a telefono bloccato.
  Ogni sveglia ha ora, giorni, nome e playlist. Il titolo della sveglia mostra già la canzone estratta.
- **Pulsante "Spotify"** sulla sveglia: ferma il suono, apre l'app e fa partire la canzone su Spotify
  (iOS non permette a un'app di avviare Spotify da sola a telefono bloccato, quindi serve sbloccare).
- **Modalità notte**: app aperta sul comodino, in carica. All'ora giusta Spotify parte **da solo**;
  la sveglia di sistema viene spostata 2 minuti dopo come riserva e tolta appena Spotify conferma.
- **Estrazione casuale** senza ripetizioni: ogni canzone esce una volta prima che il giro ricominci,
  la prima del nuovo giro non è mai l'ultima del precedente, e le modifiche alla playlist vengono seguite
  (la playlist si ricarica ogni 6 ore all'apertura, o tirando giù la lista).
- **Prova adesso** nella modifica della sveglia, ed **Estrai un'altra canzone** se quella uscita non piace.

La logica pura (estrazione, orari, lettura delle risposte Spotify, versioni) è nel pacchetto `WakeCore`,
provato con `swift test`. L'app è in `Wakeify/` (SwiftUI), il progetto Xcode si genera da `project.yml` con XcodeGen.
L'icona è disegnata da `scripts/make_icon.py` durante la build.

## Build e aggiornamenti

Nel codice e nel repo restano i nomi interni `Wakeify`/`wakeify-ios`; il nome visibile è SirAndorMusic.

Ogni push su `main` fa partire GitHub Actions su un Mac (`macos-26`, gratis perché il repo è pubblico):
test di WakeCore, IPA non firmato, release `v1.0.N` con `Wakeify.ipa` (restano le ultime 5),
sorgente SideStore aggiornata sul ramo `sidestore` (`source.json`) ed esito leggibile sul ramo `ci-results`
(`result.md`). L'app controlla l'ultima release a ogni apertura e propone di aggiornare da SideStore.

Nel repo non ci sono segreti: il Client ID Spotify si incolla nell'app.

## Installazione sull'iPhone (una volta sola, con il PC)

1. Sull'iPhone: App Store › **LocalDevVPN** › aprila e tocca *Connect* (consenti la VPN).
2. Sul PC Windows: installa **iTunes** dal sito Apple (non quello del Microsoft Store se dà problemi) e
   **iloader** da https://github.com/nab138/iloader/releases (file `iloader-windows-x64.msi`).
3. Collega l'iPhone col cavo, sblocca e tocca *Autorizza*. In iloader accedi con l'**Apple ID di lei**
   (gratuito va benissimo) e tocca *Install SideStore (Stable)*.
4. Sull'iPhone: Impostazioni › Privacy e sicurezza › **Modalità sviluppatore** › attiva e riavvia;
   poi Impostazioni › Generali › VPN e gestione dispositivi › fidati del profilo con la sua email.
5. Apri SideStore con LocalDevVPN connessa › *Sources* › **+** › incolla
   `https://raw.githubusercontent.com/hamzasarrat/wakeify-ios/sidestore/source.json` › installa **SirAndorMusic**.

Con l'Apple ID gratuito le app durano 7 giorni: SideStore le rinnova da solo in background se LocalDevVPN
resta accesa (oppure apri SideStore › My Apps e tocca il contatore dei giorni). Gli aggiornamenti di SirAndorMusic
compaiono in SideStore; l'app stessa mostra un avviso quando ce n'è uno.

**Senza SideStore:** si può installare direttamente dal PC con iloader (importa IPA) scaricando `Wakeify.ipa`
dall'ultima release. Rinnovo ogni 7 giorni e aggiornamenti vanno rifatti da iloader col telefono collegato.

## Collegare Spotify (una volta sola)

Da febbraio 2026 Spotify fa usare le sue API alle app personali solo se l'app sviluppatore appartiene a un
account **Premium**: va creata con l'account di lei.

1. https://developer.spotify.com/dashboard › *Create app* (nome e descrizione a piacere).
2. **Redirect URI**: `sirandormusic://callback`. Spunta **Web API** e **iOS**; nel campo iOS *Bundle ID* metti quello
   mostrato nell'app (Impostazioni di SirAndorMusic, si copia con un tocco: SideStore lo modifica aggiungendo un codice).
3. Copia il **Client ID** e incollalo in SirAndorMusic › ingranaggio › Client ID › *Accedi a Spotify*.
4. Tocca *Prova: fai partire Spotify* e conferma nell'app Spotify: così la mattina parte senza domande.

Le playlist che funzionano sono quelle sue o di cui è collaboratrice (limite di Spotify per le app personali):
per usarne una di altri basta salvarne una copia (in Spotify: ⋯ › Aggiungi a un'altra playlist).
