<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/banner-dark.webp">
  <img src="docs/screenshots/banner-light.webp" width="100%" alt="XMDial — réglages du Sony WH-1000XM6 sur Mac">
</picture>

<div align="center">

**[Télécharger pour Mac](https://kennardy.github.io/xmdial/fr/#install)** · [Site web](https://kennardy.github.io/xmdial/fr/) · [Guides](https://kennardy.github.io/xmdial/fr/#guides)

[English](README.md)&nbsp; [Deutsch](README.de.md)&nbsp; [Español](README.es.md)&nbsp; **Français**&nbsp; [Italiano](README.it.md)&nbsp; [Português (Brasil)](README.pt-BR.md)&nbsp; [हिन्दी](README.hi.md)&nbsp; [日本語](README.ja.md)&nbsp; [한국어](README.ko.md)&nbsp; [Русский](README.ru.md)&nbsp; [简体中文](README.zh-Hans.md)&nbsp; [繁體中文](README.zh-Hant.md)

</div>

# XMDial — réglages du Sony WH-1000XM6 sur Mac

**Réglez votre casque sans sortir votre téléphone.** XMDial est une application gratuite pour la barre des menus de macOS. Activez la réduction de bruit, dosez le son ambiant, réglez l’égaliseur à dix bandes et changez de source audio en mode Multipoint.

**Le volume change, mais deux appuis sur l’écouteur droit ne mettent plus la musique en pause ?** XMDial peut rétablir la lecture, la pause, le changement de piste par balayage et la pause automatique au retrait du casque, sans devoir rétablir la connexion Bluetooth. [Vérifier la pause et le changement de piste](https://kennardy.github.io/xmdial/fr/touch-controls/)

<p align="center">
  <img src="docs/screenshots/fr-home.png" width="328" alt="Réglages audio dans la barre des menus du Mac">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="site/assets/screens/fr-gestures.webp">
    <img src="docs/screenshots/fr-gesture.gif" width="328" alt="XMDial vérifie le double appui, transmet la commande de lecture ou de pause, puis détecte le balayage pour passer au morceau suivant.">
  </picture>
</p>

*Les données affichées sont des exemples. L’historique des gestes montre un double appui suivi d’un balayage vers l’avant.*

<details>
<summary>Voir l’égaliseur, l’historique d’écoute, les sources Multipoint et le délai d’arrêt automatique</summary>

<p align="center">
  <img src="site/assets/screens/fr-eq.webp" width="328" alt="XMDial · Égaliseur">
  <img src="site/assets/screens/fr-stats.webp" width="328" alt="XMDial · Batterie">
</p>
<p align="center">
  <img src="site/assets/screens/fr-sources.webp" width="328" alt="XMDial · Sources">
  <img src="site/assets/screens/fr-power.webp" width="328" alt="XMDial · Alimentation">
</p>

</details>

<details>
<summary>Comment utiliser le suivi de la tête avec mon lecteur ?</summary>

À partir de macOS 14.2, gardez votre lecteur habituel. Activez l’audio spatial pour tout le son du Mac ou pour certaines apps. Choisissez le XM6 comme sortie stéréo et ouvrez Audio spatial. Sélectionnez les apps, puis Suivi de la tête. Regardez droit devant vous et cliquez sur Recentrer. Le mode Fixe fonctionne sans capteur. Désactivez l’audio spatial pour retrouver le son habituel.

Déplacez « Largeur de la scène » vers la droite pour écarter L et R. Le schéma indique l’angle mesuré de la tête. XMDial anticipe les rotations régulières pour réduire le décalage Bluetooth. Un mouvement brusque peut encore entraîner un retard.

Le mode Fixe élargit l’image stéréo sans déplacer les voix placées au centre. Le son mono reste inchangé. Le suivi démarre dès que le signal est stable. Le calibrage est conservé en cas de brève coupure. Au-delà de 50 %, les instruments se détachent davantage les uns des autres dans l’image stéréo.

Dans « Étalonnage audio », mesurez la latence, ajustez-la manuellement ou choisissez « Valeur de macOS » pour effacer la valeur enregistrée. L’étalonnage aide à anticiper les mouvements de tête. La latence Bluetooth reste inchangée.

Inclut les alertes et les appels diffusés sur le XM6. Tous les sons des apps sélectionnées sont traités.

<p align="center">
  <img src="site/assets/screens/fr-spatial.webp" width="328" alt="XMDial · Audio spatial">
</p>

</details>

Si XMDial vous est utile, vous pouvez lui donner une étoile sur [GitHub](https://github.com/kennardy/xmdial).

## Trois vérifications avant l’installation

1. Mettez le casque, choisissez WH-1000XM6 comme sortie stéréo et lancez un morceau sur le Mac. En mode Multipoint, vérifiez quel appareil diffuse le son.
2. Essayez la touche lecture/pause du clavier. Si elle reste également sans effet, vérifiez quel lecteur est piloté par macOS.
3. Si le casque n’émet aucun bip, vérifiez les [commandes tactiles](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001856848.html) dans Sony | Sound Connect. Pour la pause au retrait, vérifiez aussi le [capteur de port](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001861255.html) et activez cette option.

XMDial détecte les gestes sur un canal Sony distinct. Si le Mac semble avoir perdu son abonnement aux commandes Bluetooth (AVRCP), XMDial attend brièvement la commande système avant de prendre le relais. Ce délai limite les doublons. Les commandes sont suspendues pendant les appels. Les coupures de son relèvent d’un autre diagnostic.

Ouvrez **Gestes** et touchez deux fois l’écouteur. **Via macOS** indique une commande détectée par le système. **XMDial** indique que l’app a envoyé la commande. **Aucune commande envoyée** peut apparaître quand l’état du lecteur est incertain.

## Installation sur Mac avec puce Apple et macOS 14 ou version ultérieure

<details>
<summary>Nouveautés de la version 1.1.0</summary>

- À partir de macOS 14.2, gardez votre lecteur habituel. Activez l’audio spatial pour tout le son du Mac ou pour certaines apps.
- Choisissez le XM6 comme sortie stéréo et ouvrez Audio spatial. Sélectionnez les apps, puis Suivi de la tête. Regardez droit devant vous et cliquez sur Recentrer. Le mode Fixe fonctionne sans capteur. Désactivez l’audio spatial pour retrouver le son habituel.
- Déplacez « Largeur de la scène » vers la droite pour écarter L et R. Le schéma indique l’angle mesuré de la tête. XMDial anticipe les rotations régulières pour réduire le décalage Bluetooth. Un mouvement brusque peut encore entraîner un retard.
- Le mode Fixe élargit l’image stéréo sans déplacer les voix placées au centre. Le son mono reste inchangé. Le suivi démarre dès que le signal est stable. Le calibrage est conservé en cas de brève coupure. Au-delà de 50 %, les instruments se détachent davantage les uns des autres dans l’image stéréo.
- Dans « Étalonnage audio », mesurez la latence, ajustez-la manuellement ou choisissez « Valeur de macOS » pour effacer la valeur enregistrée. L’étalonnage aide à anticiper les mouvements de tête. La latence Bluetooth reste inchangée.

</details>

1. Téléchargez `XMDial-1.1.0-macOS-arm64.zip` et le fichier `.sha256` associé dans [Releases](https://github.com/kennardy/xmdial/releases). Vérifiez la somme dans le dossier de téléchargement. En cas d’échec, arrêtez l’installation.

   ```sh
   shasum -a 256 -c XMDial-1.1.0-macOS-arm64.zip.sha256
   ```

2. Quittez la version précédente, décompressez l’archive et placez l’app dans Applications. La signature est de type ad hoc, sans notarisation Apple. Consultez les [conseils d’Apple](https://support.apple.com/en-us/102445). Ne contournez jamais une alerte de logiciel malveillant ou d’app endommagée.
3. Autorisez l’accès au Bluetooth et cliquez sur le casque dans la barre des menus. Conservez le nom Bluetooth d’origine. Seul le WH-1000XM6 dispose de commandes. Les autres modèles détectés ont accès au diagnostic passif.

## Réglages depuis la barre des menus

- Choisissez la réduction de bruit, le son ambiant ou la mise en avant des voix. Passez du mode standard au mode BGM ou cinéma. Réglez Speak-to-Chat, DSEE Extreme et la source Multipoint.
- Ajustez les basses et les dix bandes de l’égaliseur. L’enregistrement remplace le réglage personnalisé sélectionné dans le casque.
- Un délai personnalisé de 1 à 1 440 minutes après le retrait nécessite que le Mac reste éveillé et XMDial connecté. Le délai Sony de 15 minutes fonctionne seul. Le bouton ∞ désactive l’arrêt automatique sur le casque, même sans Mac.

## Guides

- [Quelles alternatives à Sony Sound Connect sur Mac ?](https://kennardy.github.io/xmdial/fr/sony-sound-connect-mac/)
- [Régler l’égaliseur et les basses](https://kennardy.github.io/xmdial/fr/equalizer/)
- [Réduction de bruit et son ambiant](https://kennardy.github.io/xmdial/fr/noise-cancelling/)
- [Modifier le délai d’arrêt automatique](https://kennardy.github.io/xmdial/fr/auto-power-off/)
- [Passer du Mac à l’iPhone avec le Multipoint](https://kennardy.github.io/xmdial/fr/multipoint/)

<a name="privacy"></a>

## Autorisations et confidentialité

**Audio spatial** — L’accès à l’audio du système est requis. Le son et les données de mouvement restent en mémoire vive sur ce Mac. Le micro intégré n’est utilisé que si vous lancez une mesure automatique, pendant environ quatre secondes. XMDial n’enregistre ni ne transmet le son et n’utilise jamais la caméra. Le traitement est désactivé au démarrage. La liste des apps et votre sélection restent en mémoire jusqu’à la fermeture de XMDial. Sélectionner un navigateur inclut ses onglets. Certains flux protégés et processus audio distincts peuvent être indisponibles. Après étalonnage, le délai de sortie est enregistré sur ce Mac pour chaque casque et chaque fréquence d’échantillonnage.

L’autonomie estimée s’affine selon votre usage. XMDial compte le temps d’écoute sur ce Mac lorsque vous portez le casque et conserve 30 jours de sessions en local, sans titre de morceau. L’app consulte les événements Bluetooth filtrés et utilise l’API privée MediaRemote. Vérifiez le rapport sous **Réglages → Diagnostic** avant de le partager. La recherche de mises à jour sur GitHub est manuelle.

Pour éviter les commandes en double, XMDial lit les événements Bluetooth des six dernières heures, puis les nouveaux événements en temps réel. L’app ne conserve aucun fichier audio et n’envoie ni télémétrie ni rapport de diagnostic. GitHub peut voir votre adresse IP lors de la recherche de mises à jour. Le téléchargement et l’installation restent manuels.

## Contribuez à XMDial

Vous avez un autre casque Sony ? Indiquez son modèle, la version du micrologiciel et les fonctions que vous pouvez tester. Aucune connaissance en programmation n’est nécessaire.

Vos pull requests sont les bienvenues pour prendre en charge d’autres modèles, corriger des bugs ou améliorer l’interface, les traductions et la documentation.

Avant d’intégrer vos modifications, nous vous demandons d’accepter leur utilisation commerciale sans partage des revenus. [CLA 1.0 (EN)](CLA.md)

[Proposer un modèle](https://github.com/kennardy/xmdial/issues/new?template=device_support.yml) · [Ajouter un profil d’appareil (RU)](docs/adding-device-support.md) · [Comment contribuer (EN)](.github/CONTRIBUTING.md)

## Compilation avec les Xcode Command Line Tools, Swift 6.1 ou ultérieur et Python 3

```sh
scripts/test.sh
scripts/build.sh
scripts/package.sh v1.1.0
```

Projet indépendant de Sony, gratuit à la maison comme au travail. La

## Licence et conditions de contribution

[XMDial Community License 1.1 (EN)](LICENSE) · [CLA 1.0 (EN)](CLA.md) · [xmdial@icloud.com](mailto:xmdial@icloud.com)

Cette version est gratuite à titre personnel et professionnel. Vous pouvez distribuer gratuitement des versions modifiées avec le code source complet et les mentions d’auteur, aux mêmes conditions. La vente, l’accès payant, l’intégration à d’autres produits et les versions à code fermé exigent une autorisation écrite distincte.

Avec le CLA, vous conservez vos droits d’auteur et autorisez le créateur de XMDial à utiliser vos contributions pour des versions propriétaires, des fonctions payantes et des abonnements. L’accord ne prévoit ni redevances ni partage des revenus.

Ceci est un résumé. Les textes complets en anglais font foi.

[GitHub Issues](https://github.com/kennardy/xmdial/issues) · [SECURITY](SECURITY.md) · [CHANGELOG](CHANGELOG.md)
