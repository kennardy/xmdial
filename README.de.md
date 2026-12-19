<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/banner-dark.webp">
  <img src="docs/screenshots/banner-light.webp" width="100%" alt="XMDial — Sony WH-1000XM6 am Mac steuern">
</picture>

<div align="center">

**[Für Mac laden](https://kennardy.github.io/xmdial/de/#install)** · [Website](https://kennardy.github.io/xmdial/de/) · [Anleitungen](https://kennardy.github.io/xmdial/de/#guides)

[English](README.md)&nbsp; **Deutsch**&nbsp; [Español](README.es.md)&nbsp; [Français](README.fr.md)&nbsp; [Italiano](README.it.md)&nbsp; [Português (Brasil)](README.pt-BR.md)&nbsp; [हिन्दी](README.hi.md)&nbsp; [日本語](README.ja.md)&nbsp; [한국어](README.ko.md)&nbsp; [Русский](README.ru.md)&nbsp; [简体中文](README.zh-Hans.md)&nbsp; [繁體中文](README.zh-Hant.md)

</div>

# XMDial — Sony WH-1000XM6 am Mac steuern

**Stell deine Kopfhörer ohne Smartphone ein.** XMDial ist eine kostenlose App für die macOS-Menüleiste. Schalte die Geräuschunterdrückung ein, passe den Umgebungsklang an, stelle den 10-Band-Equalizer ein und wechsle bei Multipoint die Audioquelle.

**Die Lautstärke lässt sich ändern, aber zweimaliges Tippen auf die rechte Ohrmuschel pausiert die Musik nicht mehr?** XMDial kann ausgebliebene Befehle für Wiedergabe, Pause und Titelwechsel nachholen. Das gilt auch für die automatische Pause beim Absetzen. Die Bluetooth-Verbindung bleibt bestehen. [Wiedergabe, Pause und Titelwechsel prüfen](https://kennardy.github.io/xmdial/de/touch-controls/)

<p align="center">
  <img src="docs/screenshots/de-home.png" width="328" alt="Klangeinstellungen in der Mac-Menüleiste">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="site/assets/screens/de-gestures.webp">
    <img src="docs/screenshots/de-gesture.gif" width="328" alt="XMDial prüft das Doppeltippen, sendet den Befehl für Wiedergabe oder Pause und verarbeitet anschließend die Wischgeste zum nächsten Titel.">
  </picture>
</p>

*Die Ansichten zeigen Beispieldaten. Im Gestenverlauf siehst du ein Doppeltippen und eine Wischgeste nach vorn.*

<details>
<summary>Equalizer, Hörverlauf, Multipoint-Quellen und Abschalttimer anzeigen</summary>

<p align="center">
  <img src="site/assets/screens/de-eq.webp" width="328" alt="XMDial · Equalizer">
  <img src="site/assets/screens/de-stats.webp" width="328" alt="XMDial · Akku">
</p>
<p align="center">
  <img src="site/assets/screens/de-sources.webp" width="328" alt="XMDial · Quellen">
  <img src="site/assets/screens/de-power.webp" width="328" alt="XMDial · Energie">
</p>

</details>

<details>
<summary>Wie nutze ich Kopftracking mit meinem Player?</summary>

Ab macOS 14.2 kannst du mit deinem gewohnten Player hören. Aktiviere 3D-Audio für den ganzen Mac oder für einzelne Apps. Wähle die XM6 als Stereoausgabe und öffne „3D-Audio“. Wähle zuerst die Apps und dann „Mit Kopftracking“. Schau geradeaus und klicke auf „Neu zentrieren“. „Statisch“ funktioniert ohne Sensor. Schalte 3D-Audio für normalen Ton aus.

Ziehe „Bühnenbreite“ nach rechts, um L und R weiter auseinanderzurücken. Die Grafik zeigt den gemessenen Kopfwinkel. XMDial berechnet gleichmäßige Drehungen voraus, um die Bluetooth-Verzögerung zu verringern. Bei schnellen Richtungswechseln kann der Ton nachlaufen.

„Statisch“ verbreitert das Stereobild. Gesang in der Mitte bleibt an seinem Platz. Mono bleibt unverändert. Die Kopfverfolgung beginnt jetzt bei stabilem Signal. Bei kurzen Aussetzern bleibt die Kalibrierung erhalten. Über 50 % rücken die Instrumente im Stereobild deutlicher auseinander.

Unter „Audiokalibrierung“ kannst du die Verzögerung messen, manuell anpassen oder mit „macOS-Wert nutzen“ den gespeicherten Wert löschen. Die Kalibrierung hilft, Kopfbewegungen vorherzusagen. Die Bluetooth-Latenz bleibt gleich.

Auch Hinweise und Anrufe, die über die XM6 ausgegeben werden. Alle Töne der ausgewählten Apps werden verarbeitet.

<p align="center">
  <img src="site/assets/screens/de-spatial.webp" width="328" alt="XMDial · 3D-Audio">
</p>

</details>

Wenn dir XMDial hilft, freuen wir uns über einen Stern auf [GitHub](https://github.com/kennardy/xmdial).

## Was du vor der Installation prüfen kannst

1. Setze den Kopfhörer auf, wähle WH-1000XM6 als Stereoausgabe und starte einen Titel auf dem Mac. Prüfe bei Multipoint, welches Gerät gerade Musik abspielt.
2. Probiere die Wiedergabetaste auf der Mac-Tastatur. Reagiert auch sie nicht, prüfe, welchen Player macOS steuert.
3. Bleibt der Signalton aus, prüfe die [Touch-Steuerung](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001856848.html) in Sony | Sound Connect. Für die automatische Pause müssen die entsprechende Einstellung und die [Trageerkennung](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001861255.html) funktionieren.

XMDial erkennt Gesten über einen separaten Sony-Kanal. Gibt es Hinweise darauf, dass der Mac keine AVRCP-Befehle mehr empfängt, wartet XMDial kurz auf den Systembefehl, um eine doppelte Eingabe zu vermeiden. Während eines Anrufs setzt die Steuerung aus. Tonaussetzer haben andere mögliche Ursachen.

Öffne **Gesten** und tippe zweimal. **Über macOS** zeigt einen vom System erkannten Befehl an. Bei **XMDial** hat die App ihn gesendet. **Kein Befehl gesendet** kann bedeuten, dass der Zustand des Players unklar war.

## Installation auf einem Mac mit Apple Silicon und macOS 14 oder neuer

<details>
<summary>Neu in 1.1.0</summary>

- Ab macOS 14.2 kannst du mit deinem gewohnten Player hören. Aktiviere 3D-Audio für den ganzen Mac oder für einzelne Apps.
- Wähle die XM6 als Stereoausgabe und öffne „3D-Audio“. Wähle zuerst die Apps und dann „Mit Kopftracking“. Schau geradeaus und klicke auf „Neu zentrieren“. „Statisch“ funktioniert ohne Sensor. Schalte 3D-Audio für normalen Ton aus.
- Ziehe „Bühnenbreite“ nach rechts, um L und R weiter auseinanderzurücken. Die Grafik zeigt den gemessenen Kopfwinkel. XMDial berechnet gleichmäßige Drehungen voraus, um die Bluetooth-Verzögerung zu verringern. Bei schnellen Richtungswechseln kann der Ton nachlaufen.
- „Statisch“ verbreitert das Stereobild. Gesang in der Mitte bleibt an seinem Platz. Mono bleibt unverändert. Die Kopfverfolgung beginnt jetzt bei stabilem Signal. Bei kurzen Aussetzern bleibt die Kalibrierung erhalten. Über 50 % rücken die Instrumente im Stereobild deutlicher auseinander.
- Unter „Audiokalibrierung“ kannst du die Verzögerung messen, manuell anpassen oder mit „macOS-Wert nutzen“ den gespeicherten Wert löschen. Die Kalibrierung hilft, Kopfbewegungen vorherzusagen. Die Bluetooth-Latenz bleibt gleich.

</details>

1. Lade `XMDial-1.1.0-macOS-arm64.zip` und die zugehörige Datei `.sha256` aus den [Releases](https://github.com/kennardy/xmdial/releases) herunter. Prüfe beide im Downloadordner. Brich bei einem Fehler ab.

   ```sh
   shasum -a 256 -c XMDial-1.1.0-macOS-arm64.zip.sha256
   ```

2. Beende ältere Versionen. Entpacke die App und lege sie in „Programme“. Die App ist ad hoc signiert und von Apple nicht notarisiert. Beachte die [Hinweise von Apple](https://support.apple.com/en-us/102445). Umgehe keine Warnung vor Schadsoftware oder beschädigten Dateien.
3. Erlaube Bluetooth und klicke in der Menüleiste auf den Kopfhörer. Behalte den ursprünglichen Bluetooth-Namen bei. Nur WH-1000XM6 lassen sich steuern. Für andere erkannte Modelle gibt es lediglich eine passive Diagnose.

## Weitere Einstellungen

- Wähle ANC oder Umgebungsgeräusche, passe den Sprachfokus an und wechsle zwischen Standard, BGM und Kino. Auch Speak-to-Chat, DSEE Extreme und die Multipoint-Quelle lassen sich einstellen.
- Ändere Bass und zehn EQ-Bänder. Beim Speichern wird der gewählte benutzerdefinierte Speicherplatz im Kopfhörer überschrieben.
- Für einen eigenen Abschaltzeitraum nach dem Absetzen (1–1440 Minuten) müssen Mac und XMDial aktiv bleiben. Die 15 Minuten von Sony funktionieren unabhängig davon. ∞ deaktiviert das Abschalten dauerhaft am Kopfhörer, bis du es wieder einschaltest.

## Anleitungen

- [Alternativen zu Sony Sound Connect auf dem Mac](https://kennardy.github.io/xmdial/de/sony-sound-connect-mac/)
- [Zehnband-Equalizer und Bass einstellen](https://kennardy.github.io/xmdial/de/equalizer/)
- [Geräuschunterdrückung und Umgebungsgeräusche](https://kennardy.github.io/xmdial/de/noise-cancelling/)
- [Automatische Abschaltung ändern](https://kennardy.github.io/xmdial/de/auto-power-off/)
- [Mit Multipoint zwischen Mac und iPhone wechseln](https://kennardy.github.io/xmdial/de/multipoint/)

<a name="privacy"></a>

## Berechtigungen und Datenschutz

**3D-Audio** — Zugriff auf Systemaudio erforderlich. Ton und Bewegungsdaten bleiben im Arbeitsspeicher des Mac. Nur wenn du die automatische Messung startest, nutzt XMDial das integrierte Mikrofon etwa vier Sekunden lang. Es werden weder Audiodaten gespeichert oder übertragen noch wird die Kamera verwendet. Beim Start ist die Verarbeitung aus. App-Liste und Auswahl bleiben bis zum Beenden im Arbeitsspeicher. Die Auswahl eines Browsers umfasst alle Tabs. Geschützte Inhalte und separate Audioprozesse sind teils nicht verfügbar. Nach der Kalibrierung wird die Ausgabeverzögerung für jeden Kopfhörer und jede Abtastrate separat auf diesem Mac gespeichert.

Die Akkuprognose passt sich deinem Verbrauch an. Die Hörzeit auf diesem Mac zählt nur bei aufgesetztem Kopfhörer. Sitzungen der letzten 30 Tage bleiben lokal, ohne Titelnamen. XMDial liest gefilterte Bluetooth-Ereignisse und nutzt die private MediaRemote-API. Unter **Einstellungen → Diagnose** kannst du den Bericht vor dem Teilen prüfen. Die Updateprüfung bei GitHub erfolgt nur auf Wunsch.

Um doppelte Befehle zu vermeiden, liest XMDial die Bluetooth-Ereignisse der letzten sechs Stunden und danach laufend neue Ereignisse. XMDial speichert kein Audio. Es sendet keine Telemetrie oder Diagnoseberichte. Bei der Updateprüfung kann GitHub deine IP-Adresse sehen. Updates werden nicht automatisch heruntergeladen oder installiert.

## Hilf mit bei XMDial

Du hast ein anderes Kopfhörermodell von Sony? Nenne uns das Modell, die Firmware-Version und die Funktionen, die du testen kannst. Dafür brauchst du keine Programmierkenntnisse.

Wir freuen uns über Pull Requests für weitere Modelle, Fehlerbehebungen und Verbesserungen an der Oberfläche, den Übersetzungen oder der Dokumentation.

Bevor wir deinen Beitrag übernehmen, musst du der kommerziellen Nutzung ohne Umsatzbeteiligung zustimmen. [CLA 1.0 (EN)](CLA.md)

[Modell vorschlagen](https://github.com/kennardy/xmdial/issues/new?template=device_support.yml) · [Geräteprofil hinzufügen (RU)](docs/adding-device-support.md) · [So kannst du mithelfen (EN)](.github/CONTRIBUTING.md)

## Selbst kompilieren mit den Xcode Command Line Tools, Swift 6.1+ und Python 3

```sh
scripts/test.sh
scripts/build.sh
scripts/package.sh v1.1.0
```

Kostenlos für den privaten und beruflichen Gebrauch, unabhängig von Sony. Die

## Lizenz und Bedingungen für Beiträge

[XMDial Community License 1.1 (EN)](LICENSE) · [CLA 1.0 (EN)](CLA.md) · [xmdial@icloud.com](mailto:xmdial@icloud.com)

Diese Version ist privat und beruflich kostenlos nutzbar. Forks dürfen unter denselben Bedingungen kostenlos mit vollständigem Quellcode und Urheberangaben weitergegeben werden. Verkauf, kostenpflichtiger Zugang, Einbindung in andere Produkte und geschlossene Versionen erfordern eine gesonderte schriftliche Erlaubnis.

Mit dem CLA behalten Mitwirkende ihre Urheberrechte. Sie erlauben dem Entwickler von XMDial, ihre Beiträge auch für proprietäre Versionen, kostenpflichtige Funktionen und Abos zu nutzen. Das CLA sieht weder Lizenzgebühren noch eine Umsatzbeteiligung vor.

Dies ist eine Zusammenfassung. Maßgeblich sind die englischen Originaltexte.

[GitHub Issues](https://github.com/kennardy/xmdial/issues) · [SECURITY](SECURITY.md) · [CHANGELOG](CHANGELOG.md)
