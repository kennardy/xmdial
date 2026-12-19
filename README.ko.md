<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/banner-dark.webp">
  <img src="docs/screenshots/banner-light.webp" width="100%" alt="XMDial — Mac에서 Sony WH-1000XM6 설정하기">
</picture>

<div align="center">

**[Mac용 다운로드](https://kennardy.github.io/xmdial/ko/#install)** · [웹사이트](https://kennardy.github.io/xmdial/ko/) · [사용 가이드](https://kennardy.github.io/xmdial/ko/#guides)

[English](README.md)&nbsp; [Deutsch](README.de.md)&nbsp; [Español](README.es.md)&nbsp; [Français](README.fr.md)&nbsp; [Italiano](README.it.md)&nbsp; [Português (Brasil)](README.pt-BR.md)&nbsp; [हिन्दी](README.hi.md)&nbsp; [日本語](README.ja.md)&nbsp; **한국어**&nbsp; [Русский](README.ru.md)&nbsp; [简体中文](README.zh-Hans.md)&nbsp; [繁體中文](README.zh-Hant.md)

</div>

# XMDial — Mac에서 Sony WH-1000XM6 설정하기

**휴대폰 없이 헤드폰을 설정하세요.** XMDial는 macOS 메뉴 막대에서 사용하는 무료 앱입니다. 노이즈 캔슬링을 켜거나 끄고, 주변 소리와 10밴드 이퀄라이저를 조절하고, 멀티포인트로 연결된 기기 중에서 재생할 기기를 선택할 수 있습니다.

**음량은 조절되는데 오른쪽 이어컵을 두 번 탭해도 음악이 멈추지 않나요?** XMDial는 Mac에 전달되지 않은 재생, 일시 정지, 이전 곡 및 다음 곡 명령을 대신 보낼 수 있습니다. 헤드폰을 벗을 때 자동으로 일시 정지하는 기능도 지원합니다. Bluetooth를 다시 연결할 필요가 없습니다. [일시 정지와 곡 넘기기 문제 해결하기](https://kennardy.github.io/xmdial/ko/touch-controls/)

<p align="center">
  <img src="docs/screenshots/ko-home.png" width="328" alt="Mac 메뉴 막대의 사운드 설정">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="site/assets/screens/ko-gestures.webp">
    <img src="docs/screenshots/ko-gesture.gif" width="328" alt="XMDial이 두 번 탭하는 동작을 확인해 재생 또는 일시 정지 명령을 보낸 뒤 앞으로 쓸어넘기면 다음 곡으로 넘어갑니다.">
  </picture>
</p>

*화면에는 예시 데이터가 표시됩니다. 제스처 기록에서 두 번 탭한 뒤 앞으로 쓸어넘기는 과정을 볼 수 있습니다.*

<details>
<summary>이퀄라이저, 청취 기록, 멀티포인트 재생 기기와 전원 끄기 타이머 보기</summary>

<p align="center">
  <img src="site/assets/screens/ko-eq.webp" width="328" alt="XMDial · 이퀄라이저">
  <img src="site/assets/screens/ko-stats.webp" width="328" alt="XMDial · 배터리">
</p>
<p align="center">
  <img src="site/assets/screens/ko-sources.webp" width="328" alt="XMDial · 소스">
  <img src="site/assets/screens/ko-power.webp" width="328" alt="XMDial · 전원">
</p>

</details>

<details>
<summary>내 플레이어에서 머리 추적을 어떻게 사용하나요?</summary>

macOS 14.2 이상에서 평소 쓰던 플레이어로 들어 보세요. Mac 전체 또는 선택한 앱에만 공간 음향을 적용할 수 있습니다. XM6를 스테레오 출력으로 지정하고 공간 음향을 엽니다. 앱을 먼저 선택한 후 머리 추적을 선택하세요. 정면을 보고 중앙 재설정을 클릭하세요. 고정 모드는 센서 없이도 작동합니다. 끄면 일반 소리로 돌아갑니다.

음장 너비를 오른쪽으로 밀면 L과 R이 멀어집니다. 그림에는 센서가 측정한 머리 각도가 표시됩니다. XMDial은 일정한 속도의 회전을 예측해 Bluetooth 지연을 줄입니다. 갑자기 방향을 바꾸면 소리가 늦게 따라올 수 있습니다.

고정 모드는 중앙의 보컬 위치를 그대로 두고 스테레오 음장을 넓힙니다. 모노 사운드는 바뀌지 않습니다. 신호가 안정되면 추적이 시작됩니다. 신호가 잠시 끊겨도 설정한 정면 방향이 유지됩니다. 너비를 50%보다 높이면 악기 소리가 좌우로 더 뚜렷하게 펼쳐집니다.

‘오디오 보정’에서 지연 시간을 측정하거나 직접 조정할 수 있습니다. ‘macOS 값으로 복원’을 선택하면 저장한 값이 삭제됩니다. 보정은 머리 움직임을 예측하는 데 도움이 되지만 Bluetooth 지연 시간은 그대로입니다.

XM6에서 들리는 알림과 통화도 포함됩니다. 선택한 앱의 모든 소리가 처리됩니다.

<p align="center">
  <img src="site/assets/screens/ko-spatial.webp" width="328" alt="XMDial · 공간 음향">
</p>

</details>

XMDial이 유용했다면 [GitHub](https://github.com/kennardy/xmdial)에서 별표를 눌러 주세요.

## 설치 전 확인 사항

1. 헤드폰을 쓰고 Mac의 스테레오 출력으로 WH-1000XM6를 선택한 뒤 음악을 재생하세요. 멀티포인트를 사용한다면 어느 기기에서 소리가 나오는지 확인하세요.
2. Mac 키보드의 재생 및 일시 정지 키를 눌러 보세요. 키도 작동하지 않으면 macOS가 어떤 플레이어를 제어하는지 확인하세요.
3. 조작음이 들리지 않으면 Sony | Sound Connect에서 [터치 센서 설정](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001856848.html)을 확인하세요. 헤드폰을 벗어도 음악이 계속 나오면 [착용 감지 센서](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001861255.html)를 확인하고 자동 일시 정지를 켜세요.

XMDial는 Sony의 별도 제어 채널로 제스처를 감지합니다. Mac에서 Bluetooth 재생 제어 프로필(AVRCP)의 알림이 끊긴 것으로 보이면 시스템 명령이 오는지 잠시 기다렸다가 필요한 명령을 보냅니다. 이렇게 하면 같은 명령이 두 번 실행될 가능성이 줄어듭니다. 통화 중에는 제어를 중단합니다. 소리 자체가 끊기는 현상은 따로 점검해야 합니다.

**제스처** 화면을 열고 이어컵을 두 번 탭하세요. **macOS 사용** 표시는 시스템 명령이 감지됐다는 뜻입니다. **XMDial** 표시는 앱이 명령을 보냈다는 뜻입니다. 플레이어 상태를 확인하기 어려우면 **명령을 보내지 않음** 표시가 나타날 수 있습니다.

## 설치 방법 · Apple Silicon Mac, macOS 14 이상

<details>
<summary>1.1.0 버전의 새로운 기능</summary>

- macOS 14.2 이상에서 평소 쓰던 플레이어로 들어 보세요. Mac 전체 또는 선택한 앱에만 공간 음향을 적용할 수 있습니다.
- XM6를 스테레오 출력으로 지정하고 공간 음향을 엽니다. 앱을 먼저 선택한 후 머리 추적을 선택하세요. 정면을 보고 중앙 재설정을 클릭하세요. 고정 모드는 센서 없이도 작동합니다. 끄면 일반 소리로 돌아갑니다.
- 음장 너비를 오른쪽으로 밀면 L과 R이 멀어집니다. 그림에는 센서가 측정한 머리 각도가 표시됩니다. XMDial은 일정한 속도의 회전을 예측해 Bluetooth 지연을 줄입니다. 갑자기 방향을 바꾸면 소리가 늦게 따라올 수 있습니다.
- 고정 모드는 중앙의 보컬 위치를 그대로 두고 스테레오 음장을 넓힙니다. 모노 사운드는 바뀌지 않습니다. 신호가 안정되면 추적이 시작됩니다. 신호가 잠시 끊겨도 설정한 정면 방향이 유지됩니다. 너비를 50%보다 높이면 악기 소리가 좌우로 더 뚜렷하게 펼쳐집니다.
- ‘오디오 보정’에서 지연 시간을 측정하거나 직접 조정할 수 있습니다. ‘macOS 값으로 복원’을 선택하면 저장한 값이 삭제됩니다. 보정은 머리 움직임을 예측하는 데 도움이 되지만 Bluetooth 지연 시간은 그대로입니다.

</details>

1. [Releases](https://github.com/kennardy/xmdial/releases)에서 `XMDial-1.1.0-macOS-arm64.zip` 파일과 해당 `.sha256` 파일을 받으세요. 다운로드 폴더에서 아래 명령을 실행하세요. 검증에 실패하면 설치를 중단하세요.

   ```sh
   shasum -a 256 -c XMDial-1.1.0-macOS-arm64.zip.sha256
   ```

2. 이전 버전을 종료하고 압축을 푼 뒤 앱을 응용 프로그램 폴더로 옮기세요. 이 앱은 임시 서명(ad hoc)을 사용하며 Apple의 공증을 받지 않았습니다. [Apple 안내](https://support.apple.com/en-us/102445)를 읽고 악성 소프트웨어나 파일 손상 경고가 나타나면 실행하지 마세요.
3. Bluetooth 접근을 허용한 다음 메뉴 막대에서 헤드폰 아이콘을 클릭하세요. Bluetooth 이름은 출고 시 이름을 유지하세요. 조작 가능한 모델은 WH-1000XM6입니다. 다른 모델은 감지된 정보만 확인할 수 있습니다.

## 헤드폰 설정

- 노이즈 캔슬링과 주변 소리 모드를 전환하고 목소리를 강조할 수 있습니다. 표준, BGM, 시네마 모드와 Speak-to-Chat, DSEE Extreme, 멀티포인트 재생 기기도 선택할 수 있습니다.
- 저음과 이퀄라이저 10개 대역을 조절할 수 있습니다. 저장하면 헤드폰에서 선택한 사용자 설정을 덮어씁니다.
- 헤드폰을 벗은 뒤 전원이 꺼질 때까지 1~1440분으로 시간을 지정할 수 있습니다. 직접 지정한 타이머를 쓰려면 Mac이 잠자기 상태로 전환되지 않도록 하고 XMDial 연결을 유지하세요. Sony 기본값인 15분은 Mac 없이도 작동합니다. ∞를 선택하면 Mac과 연결이 끊겨도 자동 전원 끄기가 비활성화된 상태로 유지됩니다.

## 사용 가이드

- [Mac에서 Sony | Sound Connect 대신 쓸 수 있는 앱](https://kennardy.github.io/xmdial/ko/sony-sound-connect-mac/)
- [10밴드 이퀄라이저 조절하기](https://kennardy.github.io/xmdial/ko/equalizer/)
- [노이즈 캔슬링과 주변 소리](https://kennardy.github.io/xmdial/ko/noise-cancelling/)
- [자동 전원 끄기 시간 변경하기](https://kennardy.github.io/xmdial/ko/auto-power-off/)
- [Mac과 iPhone 사이에서 재생 기기 전환하기](https://kennardy.github.io/xmdial/ko/multipoint/)

<a name="privacy"></a>

## 권한 및 개인정보 보호

**공간 음향** — 시스템 오디오 접근 권한이 필요합니다. 소리와 동작 데이터는 이 Mac의 메모리에서만 처리합니다. 자동 측정을 직접 시작할 때만 약 4초 동안 내장 마이크가 켜집니다. XMDial은 오디오를 저장하거나 전송하지 않으며 카메라를 사용하지 않습니다. 시작할 때는 꺼져 있습니다. 앱 목록과 선택 정보는 종료할 때까지 메모리에 유지됩니다. 브라우저를 선택하면 탭도 포함됩니다. 일부 보호된 스트림이나 별도의 오디오 프로세스는 지원되지 않을 수 있습니다. 보정 후에는 헤드폰과 샘플 레이트의 조합별로 출력 지연 값이 이 Mac에 저장됩니다.

배터리 사용 시간은 실제 소모량에 따라 보정됩니다. 헤드폰을 착용하고 이 Mac에서 재생한 시간만 집계합니다. 최근 30일간의 기록은 곡 제목 없이 Mac에 저장됩니다. XMDial은 필터링된 Bluetooth 이벤트와 비공개 MediaRemote API를 사용합니다. 보고서를 공유하기 전에 **설정 → 진단**에서 내용을 확인하세요. GitHub 업데이트는 요청할 때만 확인합니다.

명령이 중복되는 것을 막기 위해 XMDial은 지난 6시간의 Bluetooth 이벤트를 읽은 다음 새 이벤트를 실시간으로 확인합니다. 오디오를 저장하지 않으며 사용 통계나 진단 보고서를 전송하지 않습니다. 업데이트를 확인하면 GitHub에서 IP 주소를 볼 수 있습니다. 업데이트는 자동으로 다운로드되거나 설치되지 않습니다.

## XMDial을 함께 개선해요

다른 소니 헤드폰을 사용하시나요? 모델명과 펌웨어 버전, 직접 테스트할 수 있는 기능을 알려 주세요. 코딩 경험이 없어도 참여할 수 있습니다.

지원 모델 추가, 버그 수정, 인터페이스나 번역, 문서 개선을 위한 풀 리퀘스트를 환영합니다.

변경 사항을 반영하려면 수익 배분 없이 기여 내용을 상업적으로 사용하는 데 동의해야 합니다. [CLA 1.0 (EN)](CLA.md)

[모델 제안하기](https://github.com/kennardy/xmdial/issues/new?template=device_support.yml) · [기기 프로필 추가 방법 (RU)](docs/adding-device-support.md) · [참여 방법 (EN)](.github/CONTRIBUTING.md)

## 직접 빌드하기 · Xcode Command Line Tools, Swift 6.1 이상, Python 3

```sh
scripts/test.sh
scripts/build.sh
scripts/package.sh v1.1.0
```

Sony와 무관한 독립 프로젝트로 개인과 직장에서 무료로 사용할 수 있습니다.

## 라이선스 및 기여 조건

[XMDial Community License 1.1 (EN)](LICENSE) · [CLA 1.0 (EN)](CLA.md) · [xmdial@icloud.com](mailto:xmdial@icloud.com)

이 버전은 가정과 직장에서 무료로 사용할 수 있습니다. 수정 버전은 전체 소스 코드와 저작자 표시를 포함해 같은 조건으로 무료 배포할 수 있습니다. 판매, 유료 이용, 다른 제품에 통합하거나 소스를 공개하지 않는 파생 제품을 만드는 경우에는 별도의 서면 허가가 필요합니다.

CLA에 동의해도 기여자는 저작권을 유지합니다. XMDial 개발자는 기여 내용을 비공개 소스 버전, 유료 기능 및 구독 서비스에 사용할 수 있습니다. 이 계약에는 사용료 지급이나 수익 배분에 관한 약정이 없습니다.

위 내용은 요약이며 영어 원문이 우선합니다.

[GitHub Issues](https://github.com/kennardy/xmdial/issues) · [SECURITY](SECURITY.md) · [CHANGELOG](CHANGELOG.md)
