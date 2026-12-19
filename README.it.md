<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/banner-dark.webp">
  <img src="docs/screenshots/banner-light.webp" width="100%" alt="XMDial — controlla le Sony WH-1000XM6 dal Mac">
</picture>

<div align="center">

**[Scarica per Mac](https://kennardy.github.io/xmdial/it/#install)** · [Sito web](https://kennardy.github.io/xmdial/it/) · [Guide](https://kennardy.github.io/xmdial/it/#guides)

[English](README.md)&nbsp; [Deutsch](README.de.md)&nbsp; [Español](README.es.md)&nbsp; [Français](README.fr.md)&nbsp; **Italiano**&nbsp; [Português (Brasil)](README.pt-BR.md)&nbsp; [हिन्दी](README.hi.md)&nbsp; [日本語](README.ja.md)&nbsp; [한국어](README.ko.md)&nbsp; [Русский](README.ru.md)&nbsp; [简体中文](README.zh-Hans.md)&nbsp; [繁體中文](README.zh-Hant.md)

</div>

# XMDial — controlla le Sony WH-1000XM6 dal Mac

**Configura le cuffie senza prendere il telefono.** XMDial è un’app gratuita per la barra dei menu di macOS. Attiva la cancellazione del rumore, regola il suono ambientale, imposta l’equalizzatore a dieci bande e cambia la sorgente audio con Multipoint.

**Il volume cambia, ma il doppio tocco sul padiglione destro non mette più in pausa la musica?** XMDial può recuperare i comandi di riproduzione, pausa e cambio brano che il Mac non ha ricevuto. Può anche ripristinare la pausa automatica quando togli le cuffie senza doverle ricollegare via Bluetooth. [Verifica la pausa e il cambio di brano](https://kennardy.github.io/xmdial/it/touch-controls/)

<p align="center">
  <img src="docs/screenshots/it-home.png" width="328" alt="Impostazioni audio nella barra dei menu del Mac">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="site/assets/screens/it-gestures.webp">
    <img src="docs/screenshots/it-gesture.gif" width="328" alt="XMDial verifica il doppio tocco, invia il comando di riproduzione o pausa e rileva lo scorrimento per passare al brano successivo.">
  </picture>
</p>

*I pannelli mostrano dati di esempio. Nella cronologia dei gesti si vede un doppio tocco seguito da uno scorrimento in avanti.*

<details>
<summary>Mostra l’equalizzatore, la cronologia di ascolto, le sorgenti Multipoint e il timer di spegnimento</summary>

<p align="center">
  <img src="site/assets/screens/it-eq.webp" width="328" alt="XMDial · Equalizzatore">
  <img src="site/assets/screens/it-stats.webp" width="328" alt="XMDial · Batteria">
</p>
<p align="center">
  <img src="site/assets/screens/it-sources.webp" width="328" alt="XMDial · Sorgenti">
  <img src="site/assets/screens/it-power.webp" width="328" alt="XMDial · Alimentazione">
</p>

</details>

<details>
<summary>Come uso il rilevamento della testa con il mio lettore?</summary>

Da macOS 14.2 puoi usare il tuo lettore abituale. Attiva l’audio spaziale per tutto il Mac o solo per alcune app. Scegli le XM6 come uscita stereo e apri Audio spaziale. Seleziona prima le app, poi Segui la testa. Guarda davanti a te e fai clic su Ricentra. La modalità Fisso funziona senza sensore. Disattiva l’audio spaziale per tornare al suono normale.

Trascina Ampiezza della scena verso destra per distanziare L e R. Il grafico mostra l’angolo misurato della testa. XMDial anticipa le rotazioni regolari per ridurre il ritardo Bluetooth. I movimenti bruschi possono ancora causare un ritardo.

La modalità Fisso amplia il panorama stereo senza spostare le voci al centro. Il suono mono rimane invariato. Il rilevamento dei movimenti della testa inizia quando il segnale è stabile e mantiene la calibrazione durante le brevi interruzioni. Oltre il 50%, la separazione tra gli strumenti diventa più evidente.

In «Calibrazione audio» puoi misurare la latenza, regolarla manualmente o selezionare «Usa valore macOS» per cancellare il valore salvato. La calibrazione aiuta a prevedere i movimenti della testa. La latenza Bluetooth resta invariata.

Include avvisi e chiamate riprodotti sulle XM6. Vengono elaborati tutti i suoni delle app selezionate.

<p align="center">
  <img src="site/assets/screens/it-spatial.webp" width="328" alt="XMDial · Audio spaziale">
</p>

</details>

Se XMDial ti è utile, puoi lasciare una stella su [GitHub](https://github.com/kennardy/xmdial).

## Prima di installare l’app

1. Indossa le cuffie, scegli WH-1000XM6 come uscita stereo e avvia un brano sul Mac. Se usi Multipoint, verifica quale dispositivo sta riproducendo l’audio.
2. Prova il tasto di riproduzione e pausa sulla tastiera del Mac. Se anche il tasto non risponde, verifica quale lettore è controllato da macOS.
3. Se non senti il segnale acustico, controlla il [pannello touch](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001856848.html) in Sony | Sound Connect. Per la pausa automatica, attiva la pausa quando togli le cuffie e verifica il [sensore di prossimità](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001861255.html).

XMDial rileva i gesti su un canale separato di Sony. Se il Mac sembra aver perso la sottoscrizione ai comandi Bluetooth AVRCP, XMDial attende per un istante il comando di sistema prima di intervenire, così da evitare duplicati. Durante le chiamate i comandi sono sospesi. Le interruzioni dell’audio richiedono una verifica separata.

Apri **Gesti** e tocca due volte il padiglione. **Tramite macOS** indica che è stato rilevato un comando di sistema. **XMDial** indica che è stata l’app a inviarlo. **Nessun comando inviato** può comparire se lo stato del lettore è incerto.

## Installazione su Mac con chip Apple e macOS 14 o successivo

<details>
<summary>Novità della versione 1.1.0</summary>

- Da macOS 14.2 puoi usare il tuo lettore abituale. Attiva l’audio spaziale per tutto il Mac o solo per alcune app.
- Scegli le XM6 come uscita stereo e apri Audio spaziale. Seleziona prima le app, poi Segui la testa. Guarda davanti a te e fai clic su Ricentra. La modalità Fisso funziona senza sensore. Disattiva l’audio spaziale per tornare al suono normale.
- Trascina Ampiezza della scena verso destra per distanziare L e R. Il grafico mostra l’angolo misurato della testa. XMDial anticipa le rotazioni regolari per ridurre il ritardo Bluetooth. I movimenti bruschi possono ancora causare un ritardo.
- La modalità Fisso amplia il panorama stereo senza spostare le voci al centro. Il suono mono rimane invariato. Il rilevamento dei movimenti della testa inizia quando il segnale è stabile e mantiene la calibrazione durante le brevi interruzioni. Oltre il 50%, la separazione tra gli strumenti diventa più evidente.
- In «Calibrazione audio» puoi misurare la latenza, regolarla manualmente o selezionare «Usa valore macOS» per cancellare il valore salvato. La calibrazione aiuta a prevedere i movimenti della testa. La latenza Bluetooth resta invariata.

</details>

1. Scarica `XMDial-1.1.0-macOS-arm64.zip` e il relativo file `.sha256` da [Releases](https://github.com/kennardy/xmdial/releases). Esegui la verifica nella cartella dei download. Se fallisce, interrompi l’installazione.

   ```sh
   shasum -a 256 -c XMDial-1.1.0-macOS-arm64.zip.sha256
   ```

2. Chiudi la versione precedente, decomprimi l’archivio e sposta l’app in Applicazioni. L’app ha una firma ad hoc e non è stata autenticata da Apple. Leggi le [istruzioni di Apple](https://support.apple.com/en-us/102445). Non ignorare gli avvisi di software dannoso o file danneggiati.
3. Consenti l’accesso al Bluetooth e fai clic sulle cuffie nella barra dei menu. Mantieni il nome Bluetooth originale. Solo le WH-1000XM6 possono essere controllate da XMDial. Per gli altri modelli rilevati è disponibile la sola diagnostica passiva.

## Impostazioni delle cuffie

- Regola la cancellazione del rumore, il suono ambientale e la messa a fuoco delle voci. Scegli la modalità standard, BGM o cinema e gestisci Speak-to-Chat, DSEE Extreme e la sorgente Multipoint.
- Regola i bassi e le dieci bande dell’equalizzatore. Il salvataggio sovrascrive il profilo personalizzato selezionato sulle cuffie.
- Per spegnere le cuffie dopo un intervallo personalizzato da 1 a 1440 minuti, lascia XMDial connesso e il Mac attivo. Il timer Sony da 15 minuti funziona anche senza Mac. Il pulsante ∞ disattiva lo spegnimento automatico direttamente sulle cuffie.

## Guide

- [Alternative a Sony Sound Connect per Mac](https://kennardy.github.io/xmdial/it/sony-sound-connect-mac/)
- [Equalizzatore a dieci bande e bassi](https://kennardy.github.io/xmdial/it/equalizer/)
- [Cancellazione del rumore e suono ambientale](https://kennardy.github.io/xmdial/it/noise-cancelling/)
- [Cambiare il tempo di spegnimento automatico](https://kennardy.github.io/xmdial/it/auto-power-off/)
- [Passare dal Mac all’iPhone con Multipoint](https://kennardy.github.io/xmdial/it/multipoint/)

<a name="privacy"></a>

## Autorizzazioni e privacy

**Audio spaziale** — Serve l’accesso all’audio di sistema. Audio e dati di movimento restano nella memoria RAM del Mac. Il microfono integrato viene usato per circa quattro secondi solo quando avvii la misurazione automatica. XMDial non salva né invia audio e non usa mai la fotocamera. All’avvio l’elaborazione è disattivata. L’elenco delle app e la selezione restano in memoria fino alla chiusura. Se scegli un browser, includi le sue schede. Alcuni flussi protetti e processi audio separati potrebbero non essere disponibili. Dopo la calibrazione, il ritardo in uscita viene salvato su questo Mac per ciascun paio di cuffie e per ogni frequenza di campionamento.

La stima dell’autonomia si adatta ai consumi. XMDial conta l’ascolto su questo Mac mentre indossi le cuffie. Conserva in locale 30 giorni di sessioni senza titoli dei brani. Legge eventi Bluetooth filtrati e usa l’API privata MediaRemote. Controlla il rapporto in **Impostazioni → Diagnostica** prima di condividerlo. La verifica degli aggiornamenti su GitHub è manuale.

Per evitare comandi duplicati, XMDial legge gli eventi Bluetooth delle ultime sei ore e poi quelli nuovi in tempo reale. Non salva audio e non invia dati di telemetria o rapporti diagnostici. Quando verifichi la disponibilità di aggiornamenti, GitHub può vedere il tuo indirizzo IP. Gli aggiornamenti non vengono scaricati né installati automaticamente.

## Aiutaci a migliorare XMDial

Hai un altro modello di cuffie Sony? Indicaci il modello, la versione del firmware e le funzioni che puoi provare. Non serve saper programmare.

Accogliamo volentieri le pull request per aggiungere il supporto ad altri modelli, correggere errori e migliorare l’interfaccia, le traduzioni o la documentazione.

Per integrare le tue modifiche serve il tuo consenso all’uso commerciale senza partecipazione ai ricavi. [CLA 1.0 (EN)](CLA.md)

[Proponi un modello](https://github.com/kennardy/xmdial/issues/new?template=device_support.yml) · [Aggiungere un profilo dispositivo (RU)](docs/adding-device-support.md) · [Come contribuire (EN)](.github/CONTRIBUTING.md)

## Compilazione con Xcode Command Line Tools, Swift 6.1 o successivo e Python 3

```sh
scripts/test.sh
scripts/build.sh
scripts/package.sh v1.1.0
```

Progetto indipendente da Sony, gratuito per uso personale e professionale. La

## Licenza e condizioni per i contributi

[XMDial Community License 1.1 (EN)](LICENSE) · [CLA 1.0 (EN)](CLA.md) · [xmdial@icloud.com](mailto:xmdial@icloud.com)

Questa versione è gratuita per uso personale e professionale. Puoi distribuire gratuitamente versioni modificate alle stesse condizioni, con il codice sorgente completo e l’indicazione degli autori. La vendita, l’accesso a pagamento, l’integrazione in altri prodotti e le versioni a codice chiuso richiedono un’autorizzazione scritta separata.

Con il CLA conservi i diritti d’autore e consenti al creatore di XMDial di usare i tuoi contributi in versioni proprietarie, funzionalità a pagamento e abbonamenti. L’accordo non prevede royalties né una quota dei ricavi.

Questo testo è una sintesi. Fanno fede i testi integrali in inglese.

[GitHub Issues](https://github.com/kennardy/xmdial/issues) · [SECURITY](SECURITY.md) · [CHANGELOG](CHANGELOG.md)
