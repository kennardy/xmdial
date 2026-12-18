<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/banner-dark.webp">
  <img src="docs/screenshots/banner-light.webp" width="100%" alt="XMDial — Mac पर Sony WH-1000XM6 की सेटिंग्ज़">
</picture>

<div align="center">

**[Mac के लिए डाउनलोड करें](https://kennardy.github.io/xmdial/hi/#install)** · [वेबसाइट](https://kennardy.github.io/xmdial/hi/) · [गाइड](https://kennardy.github.io/xmdial/hi/#guides)

[English](README.md)&nbsp; [Deutsch](README.de.md)&nbsp; [Español](README.es.md)&nbsp; [Français](README.fr.md)&nbsp; [Italiano](README.it.md)&nbsp; [Português (Brasil)](README.pt-BR.md)&nbsp; **हिन्दी**&nbsp; [日本語](README.ja.md)&nbsp; [한국어](README.ko.md)&nbsp; [Русский](README.ru.md)&nbsp; [简体中文](README.zh-Hans.md)&nbsp; [繁體中文](README.zh-Hant.md)

</div>

# XMDial — Mac पर Sony WH-1000XM6 की सेटिंग्ज़

**फ़ोन के बिना अपने हेडफ़ोन सेट करें।** XMDial, macOS के मेनू बार में चलने वाला एक मुफ़्त ऐप है। नॉइज़ कैंसलेशन चालू करें, आसपास की आवाज़ का स्तर बदलें, दस बैंड वाला इक्वलाइज़र सेट करें और Multipoint से जुड़े डिवाइस में से ऑडियो का स्रोत चुनें।

**वॉल्यूम बदल रहा है, लेकिन दाएँ ईयर कप पर दो बार टैप करने से संगीत नहीं रुकता?** अगर Mac तक संगीत चलाने, रोकने या ट्रैक बदलने की कमांड नहीं पहुँचती, तो XMDial उसे भेज सकता है। हेडफ़ोन उतारने पर संगीत अपने आप रोकने में भी यह मदद करता है। इसके लिए Bluetooth दोबारा कनेक्ट करने की ज़रूरत नहीं पड़ती। [पॉज़ और ट्रैक बदलने की जाँच करें](https://kennardy.github.io/xmdial/hi/touch-controls/)

<p align="center">
  <img src="docs/screenshots/hi-home.png" width="328" alt="Mac के मेनू बार में साउंड सेटिंग्स">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="site/assets/screens/hi-gestures.webp">
    <img src="docs/screenshots/hi-gesture.gif" width="328" alt="XMDial दो बार टैप करने पर जाँच करके चलाने या रोकने का कमांड भेजता है। फिर आगे स्वाइप करने पर अगला गाना चलाता है।">
  </picture>
</p>

*पैनल में उदाहरण के लिए डेटा दिखाया गया है। जेस्चर के इतिहास में पहले दो बार टैप करना और फिर आगे स्वाइप करना दिखता है।*

<details>
<summary>इक्वलाइज़र, सुनने का इतिहास, Multipoint के ऑडियो स्रोत और बंद होने का टाइमर देखें</summary>

<p align="center">
  <img src="site/assets/screens/hi-eq.webp" width="328" alt="XMDial · इक्वलाइज़र">
  <img src="site/assets/screens/hi-stats.webp" width="328" alt="XMDial · बैटरी">
</p>
<p align="center">
  <img src="site/assets/screens/hi-sources.webp" width="328" alt="XMDial · स्रोत">
  <img src="site/assets/screens/hi-power.webp" width="328" alt="XMDial · पावर">
</p>

</details>

अगर XMDial आपके काम आया है, तो आप इसे [GitHub](https://github.com/kennardy/xmdial) पर स्टार दे सकते हैं।

## इंस्टॉल करने से पहले क्या जाँचें

1. हेडफ़ोन पहनें। Mac के स्टीरियो आउटपुट में WH-1000XM6 चुनकर कोई गाना चलाएँ। अगर आप Multipoint इस्तेमाल करते हैं, तो देखें कि आवाज़ इसी Mac से आ रही है।
2. Mac के कीबोर्ड पर प्ले/पॉज़ बटन दबाएँ। अगर यह भी काम नहीं करता, तो देखें कि macOS किस प्लेयर को नियंत्रित कर रहा है।
3. अगर टैप करने पर बीप सुनाई नहीं देती, तो Sony | Sound Connect में [टच कंट्रोल](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001856848.html) की सेटिंग देखें। अगर सिर्फ़ हेडफ़ोन उतारने पर संगीत नहीं रुकता, तो [पहनने का पता लगाने वाला सेंसर](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001861255.html) जाँचें और उतारने पर संगीत रोकने का विकल्प चालू करें।

XMDial को Sony के एक अलग कंट्रोल चैनल से जेस्चर की जानकारी मिलती है। जब लगे कि Mac को Bluetooth के ज़रिए प्लेयर की कमांड (AVRCP) नहीं मिल रही हैं, तो XMDial कमांड भेजने से पहले थोड़ी देर इंतज़ार करता है। इससे एक ही काम दो बार होने की संभावना घटती है। कॉल के दौरान कंट्रोल रुक जाते हैं। अगर आवाज़ बीच-बीच में कट रही है, तो उसकी वजह अलग से जाँचनी होगी।

**जेस्चर** खोलें और दाएँ ईयरकप पर दो बार टैप करें। **macOS से** दिखने का मतलब है कि सिस्टम की कमांड मिली। **XMDial** का मतलब है कि ऐप ने कमांड भेजी। प्लेयर की स्थिति साफ़ न होने पर **कमांड नहीं भेजी गई** दिख सकता है।

## इंस्टॉल करने के लिए Apple Silicon वाला Mac और macOS 14 या बाद का वर्शन चाहिए

1. [Releases](https://github.com/kennardy/xmdial/releases) से `XMDial-1.0.0-macOS-arm64.zip` और उसकी `.sha256` फ़ाइल डाउनलोड करें। डाउनलोड फ़ोल्डर में नीचे दी गई कमांड चलाएँ। जाँच विफल हो तो इंस्टॉल न करें।

   ```sh
   shasum -a 256 -c XMDial-1.0.0-macOS-arm64.zip.sha256
   ```

2. पुराना वर्शन बंद करें। ZIP खोलकर ऐप को Applications फ़ोल्डर में ले जाएँ। ऐप पर ad hoc हस्ताक्षर हैं। Apple ने इसे नोटराइज़ नहीं किया है। [Apple के निर्देश](https://support.apple.com/en-us/102445) पढ़ें। अगर हानिकारक सॉफ़्टवेयर या ख़राब फ़ाइल की चेतावनी मिले, तो ऐप न खोलें।
3. Bluetooth की अनुमति दें और मेनू बार में हेडफ़ोन के आइकन पर क्लिक करें। हेडफ़ोन का मूल Bluetooth नाम बनाए रखें। XMDial से सिर्फ़ WH-1000XM6 को नियंत्रित कर सकते हैं। दूसरे मॉडल मिलने पर केवल उनकी स्थिति देख सकते हैं।

## हेडफ़ोन की सेटिंग्ज़

- नॉइज़ कैंसलेशन या आसपास की आवाज़ चुनें और बातचीत पर फ़ोकस करें। स्टैंडर्ड, BGM और सिनेमा मोड बदलें। Speak-to-Chat, DSEE Extreme और Multipoint का ऑडियो स्रोत भी सेट कर सकते हैं।
- बास और इक्वलाइज़र के दस बैंड बदलें। सेव करने पर हेडफ़ोन में चुनी हुई कस्टम प्रोफ़ाइल की पुरानी सेटिंग्ज़ बदल जाएँगी।
- उतारने के 1 से 1440 मिनट बाद हेडफ़ोन बंद करने का समय चुनें। अपना टाइमर चलाने के लिए Mac को स्लीप मोड में न जाने दें और XMDial कनेक्ट रखें। Sony का 15 मिनट का टाइमर Mac के बिना भी चलता है। ∞ से हेडफ़ोन का अपने आप बंद होना रुक जाता है। Mac हटाने पर भी यह सेटिंग बनी रहती है।

## गाइड

- [Mac पर Sony Sound Connect के विकल्प](https://kennardy.github.io/xmdial/hi/sony-sound-connect-mac/)
- [इक्वलाइज़र और बास सेट करें](https://kennardy.github.io/xmdial/hi/equalizer/)
- [नॉइज़ कैंसलिंग और आसपास की आवाज़](https://kennardy.github.io/xmdial/hi/noise-cancelling/)
- [अपने आप बंद होने का समय बदलें](https://kennardy.github.io/xmdial/hi/auto-power-off/)
- [Multipoint से Mac और iPhone के बीच स्विच करें](https://kennardy.github.io/xmdial/hi/multipoint/)

<a name="privacy"></a>

## अनुमतियाँ और निजता

बैटरी का अनुमान आपके इस्तेमाल के हिसाब से बदलता है। XMDial सिर्फ़ हेडफ़ोन पहनकर इस Mac पर सुना गया समय गिनता है। पिछले 30 दिनों के सत्र Mac पर ही रहते हैं। गानों के नाम सेव नहीं होते। ऐप चुने हुए Bluetooth इवेंट पढ़ता है और निजी MediaRemote API का इस्तेमाल करता है। रिपोर्ट साझा करने से पहले उसे **सेटिंग्ज़ → जाँच** में देखें। GitHub पर अपडेट आपकी माँग पर ही जाँचे जाते हैं।

एक ही कमांड दो बार भेजने से बचने के लिए XMDial पिछले छह घंटों के Bluetooth इवेंट पढ़ता है और फिर नए इवेंट पर नज़र रखता है। ऐप माइक्रोफ़ोन का इस्तेमाल नहीं करता, ऑडियो रिकॉर्ड नहीं करता और टेलीमेट्री या जाँच रिपोर्ट नहीं भेजता। अपडेट की जाँच करते समय GitHub को आपका IP पता दिख सकता है। अपडेट अपने आप डाउनलोड या इंस्टॉल नहीं होते।

## XMDial को बेहतर बनाने में मदद करें

क्या आपके पास Sony के किसी दूसरे मॉडल के हेडफ़ोन हैं? हमें मॉडल का नाम, फ़र्मवेयर का वर्शन और वे सुविधाएँ बताएँ जिन्हें आप जाँच सकते हैं। इसके लिए कोड लिखने की ज़रूरत नहीं है।

दूसरे मॉडल के लिए सपोर्ट जोड़ने, बग ठीक करने या इंटरफ़ेस, अनुवाद और दस्तावेज़ों को बेहतर बनाने के लिए हमें पुल रिक्वेस्ट भेजें।

आपके बदलाव शामिल करने से पहले हमें आपकी सहमति चाहिए कि उनका व्यावसायिक इस्तेमाल किया जा सकता है और कमाई में आपका हिस्सा नहीं होगा। [CLA 1.0 (EN)](CLA.md)

[मॉडल सुझाएँ](https://github.com/kennardy/xmdial/issues/new?template=device_support.yml) · [डिवाइस प्रोफ़ाइल जोड़ें (RU)](docs/adding-device-support.md) · [योगदान कैसे दें (EN)](.github/CONTRIBUTING.md)

## सोर्स से बिल्ड करने के लिए Xcode Command Line Tools, Swift 6.1 या बाद का वर्शन और Python 3

```sh
scripts/test.sh
scripts/build.sh
scripts/package.sh v1.0.0
```

यह Sony से स्वतंत्र प्रोजेक्ट है। घर और काम पर इसका इस्तेमाल मुफ़्त है।

## लाइसेंस और योगदान की शर्तें

[XMDial Community License 1.1 (EN)](LICENSE) · [CLA 1.0 (EN)](CLA.md) · [xmdial@icloud.com](mailto:xmdial@icloud.com)

इस वर्शन का इस्तेमाल घर और काम पर मुफ़्त है। बदले हुए वर्शन को आप उन्हीं शर्तों पर पूरा सोर्स कोड देकर और लेखकों को श्रेय देकर मुफ़्त बाँट सकते हैं। बेचने, पैसे लेकर ऐक्सेस देने, किसी दूसरे प्रोडक्ट में शामिल करने या सोर्स कोड बंद रखने के लिए अलग से लिखित अनुमति चाहिए।

CLA के तहत आपके काम का कॉपीराइट आपके पास रहता है। आप XMDial के निर्माता को अपने योगदान का इस्तेमाल बंद सोर्स वाले वर्शन, सशुल्क सुविधाओं और सब्सक्रिप्शन में करने की अनुमति देते हैं। इस समझौते में रॉयल्टी या कमाई में हिस्से का प्रावधान नहीं है।

यह सिर्फ़ सारांश है। अंग्रेज़ी में दिए गए पूरे दस्तावेज़ ही मान्य हैं।

[GitHub Issues](https://github.com/kennardy/xmdial/issues) · [SECURITY](SECURITY.md) · [CHANGELOG](CHANGELOG.md)
