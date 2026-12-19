<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/banner-dark.webp">
  <img src="docs/screenshots/banner-light.webp" width="100%" alt="XMDial — 在 Mac 上设置 Sony WH-1000XM6">
</picture>

<div align="center">

**[下载 Mac 版](https://kennardy.github.io/xmdial/zh-Hans/#install)** · [项目网站](https://kennardy.github.io/xmdial/zh-Hans/) · [使用指南](https://kennardy.github.io/xmdial/zh-Hans/#guides)

[English](README.md)&nbsp; [Deutsch](README.de.md)&nbsp; [Español](README.es.md)&nbsp; [Français](README.fr.md)&nbsp; [Italiano](README.it.md)&nbsp; [Português (Brasil)](README.pt-BR.md)&nbsp; [हिन्दी](README.hi.md)&nbsp; [日本語](README.ja.md)&nbsp; [한국어](README.ko.md)&nbsp; [Русский](README.ru.md)&nbsp; **简体中文**&nbsp; [繁體中文](README.zh-Hant.md)

</div>

# XMDial — 在 Mac 上设置 Sony WH-1000XM6

**不用拿出手机，就能调整耳机设置。** XMDial 是一款免费的 macOS 菜单栏应用。你可以切换降噪模式、调节环境声、设置十段均衡器，还能在多点连接时切换音源。

**音量能调，双击右耳罩却无法暂停音乐？** XMDial 可以补发 Mac 漏掉的播放、暂停和切歌指令，也能在摘下耳机时帮你自动暂停音乐。整个过程无需重新连接蓝牙。 [排查暂停和切歌问题](https://kennardy.github.io/xmdial/zh-Hans/touch-controls/)

<p align="center">
  <img src="docs/screenshots/zh-Hans-home.png" width="328" alt="Mac 菜单栏中的声音设置">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="site/assets/screens/zh-Hans-gestures.webp">
    <img src="docs/screenshots/zh-Hans-gesture.gif" width="328" alt="XMDial 检测到双击后发送播放或暂停指令，随后识别向前滑动的手势并切换到下一首。">
  </picture>
</p>

*界面使用示例数据。手势记录演示了先双击再向前滑动的过程。*

<details>
<summary>查看均衡器、收听记录、多点连接音源和自动关机计时器</summary>

<p align="center">
  <img src="site/assets/screens/zh-Hans-eq.webp" width="328" alt="XMDial · 均衡器">
  <img src="site/assets/screens/zh-Hans-stats.webp" width="328" alt="XMDial · 电池">
</p>
<p align="center">
  <img src="site/assets/screens/zh-Hans-sources.webp" width="328" alt="XMDial · 音频来源">
  <img src="site/assets/screens/zh-Hans-power.webp" width="328" alt="XMDial · 电源">
</p>

</details>

<details>
<summary>如何在常用的播放器中使用头部跟踪？</summary>

在 macOS 14.2 或更高版本上，继续使用你常用的播放器。可以为整个 Mac 或指定的 App 开启空间音频。 将 XM6 设为立体声输出，打开「空间音频」。先选择 App，再选「头部跟踪」。面向正前方，点按「重设正前方」。「固定」模式无需传感器。关闭空间音频即可恢复普通声音。

向右拖动「声场宽度」可拉开 L 和 R 的距离。图中显示传感器测得的头部转角。XMDial 会预测匀速转头的方向以减轻蓝牙延迟，突然转头时仍可能有延迟。

「固定」模式可拓宽立体声声场，居中的人声仍在原位。单声道声音保持不变。信号稳定后才会开始追踪。信号短暂中断时，校准结果会保留。将宽度调到 50% 以上，乐器在左右两侧的分离感会更明显。

在“音频校准”中，你可以测量延迟、手动调整，或选择“恢复 macOS 估算值”清除已保存的值。校准有助于预测头部转动，蓝牙延迟本身不变。

包括通过 XM6 播放的提醒声和通话声音。 会处理所选 App 的所有声音。

<p align="center">
  <img src="site/assets/screens/zh-Hans-spatial.webp" width="328" alt="XMDial · 空间音频">
</p>

</details>

如果 XMDial 对你有帮助，欢迎在 [GitHub](https://github.com/kennardy/xmdial) 上给项目点个星。

## 安装前先做三项检查

1. 戴好耳机，在 Mac 上将 WH-1000XM6 选为立体声输出设备，然后播放一首歌。如果启用了多点连接，请确认当前播放设备是这台 Mac。
2. 按一下 Mac 键盘上的播放／暂停键。如果键盘也无法控制音乐，请检查 macOS 当前控制的是哪个播放器。
3. 如果触摸耳罩时没有提示音，请在 Sony | Sound Connect 中检查[触摸传感器控制面板](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001856848.html)的设置。如果只有摘下耳机时无法暂停，请检查[佩戴检测](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001861255.html)并开启摘下耳机时暂停播放的选项。

XMDial 通过索尼独立的控制通道接收手势。如果检测到 Mac 可能已经收不到蓝牙媒体控制协议（AVRCP）的通知，XMDial 会先等一小会儿，再决定是否补发指令，以免同一操作执行两次。通话时会暂停控制。音乐断断续续则需要单独排查。

打开「**手势**」，双击右耳罩。「**通过 macOS**」表示检测到了系统指令。「**XMDial**」表示应用已补发指令。无法确定播放器状态时，可能会显示「**未发送命令**」。

## 安装要求和步骤（搭载 Apple 芯片的 Mac，macOS 14 或更高版本）

<details>
<summary>1.1.0 版更新内容</summary>

- 在 macOS 14.2 或更高版本上，继续使用你常用的播放器。可以为整个 Mac 或指定的 App 开启空间音频。
- 将 XM6 设为立体声输出，打开「空间音频」。先选择 App，再选「头部跟踪」。面向正前方，点按「重设正前方」。「固定」模式无需传感器。关闭空间音频即可恢复普通声音。
- 向右拖动「声场宽度」可拉开 L 和 R 的距离。图中显示传感器测得的头部转角。XMDial 会预测匀速转头的方向以减轻蓝牙延迟，突然转头时仍可能有延迟。
- 「固定」模式可拓宽立体声声场，居中的人声仍在原位。单声道声音保持不变。信号稳定后才会开始追踪。信号短暂中断时，校准结果会保留。将宽度调到 50% 以上，乐器在左右两侧的分离感会更明显。
- 在“音频校准”中，你可以测量延迟、手动调整，或选择“恢复 macOS 估算值”清除已保存的值。校准有助于预测头部转动，蓝牙延迟本身不变。

</details>

1. 从 [Releases](https://github.com/kennardy/xmdial/releases) 下载 `XMDial-1.1.0-macOS-arm64.zip` 和对应的 `.sha256` 文件。在下载目录中运行以下命令。如果校验失败，请停止安装。

   ```sh
   shasum -a 256 -c XMDial-1.1.0-macOS-arm64.zip.sha256
   ```

2. 退出旧版本，解压后将应用移至「应用程序」文件夹。此版本使用临时签名（ad hoc），未经 Apple 公证。请阅读 [Apple 的说明](https://support.apple.com/en-us/102445)。如果系统提示存在恶意软件或应用已损坏，请勿强行打开。
3. 允许蓝牙访问，然后点按菜单栏中的耳机图标。请保留耳机出厂时的蓝牙名称。目前仅支持控制 WH-1000XM6，其他可识别的机型只能查看被动诊断信息。

## 在 Mac 上调整耳机设置

- 切换降噪和环境声模式，调整环境声级别并突出人声。还可以选择标准、BGM 或影院模式，设置 Speak-to-Chat、DSEE Extreme，或切换多点连接的音源。
- 调整低音和十段均衡器。保存时会覆盖耳机中选定的自定义预设。
- 可设定摘下耳机 1 到 1440 分钟后自动关机。使用自定义时间时，Mac 需保持唤醒，XMDial 也要保持连接。索尼默认的 15 分钟定时无需 Mac。点按 ∞ 会关闭耳机本身的自动关机功能，断开 Mac 后设置仍然有效。

## 使用指南

- [在 Mac 上使用 Sony | Sound Connect 的替代方案](https://kennardy.github.io/xmdial/zh-Hans/sony-sound-connect-mac/)
- [调整十段均衡器](https://kennardy.github.io/xmdial/zh-Hans/equalizer/)
- [降噪和环境声](https://kennardy.github.io/xmdial/zh-Hans/noise-cancelling/)
- [更改自动关机时间](https://kennardy.github.io/xmdial/zh-Hans/auto-power-off/)
- [在 Mac 与 iPhone 之间切换](https://kennardy.github.io/xmdial/zh-Hans/multipoint/)

<a name="privacy"></a>

## 权限与隐私

**空间音频** — 需要访问系统音频。声音和运动数据仅在这台 Mac 的内存中处理。只有在你主动开始自动测量时，XMDial 才会使用内置麦克风约 4 秒。音频不会保存或发送，也不会使用摄像头。 启动时默认关闭。App 列表和选择仅在内存中保留至退出。选择浏览器会包含其所有标签页。部分受保护的音频流和独立音频进程可能无法使用。校准后，输出延迟值会按耳机和采样率的组合分别保存在这台 Mac 上。

剩余续航时间会根据实际耗电情况调整。XMDial 只统计戴着耳机在这台 Mac 上播放的时间，最近 30 天的记录保存在本机，不保存歌名。应用会读取筛选后的蓝牙事件并使用非公开的 MediaRemote API。分享前可在「**设置 → 诊断**」中预览报告。只有手动检查更新时才会向 GitHub 查询版本。

为避免重复发送指令，XMDial 会读取过去 6 小时内的蓝牙事件，之后实时查看新事件。应用不会保存音频或发送遥测数据和诊断报告。检查更新时，GitHub 可以看到你的 IP 地址。应用不会自动下载或安装更新。

## 一起改进 XMDial

你用的是其他型号的索尼耳机吗？请告诉我们耳机型号、固件版本以及你能帮忙测试的功能。不会编程也能参与。

欢迎提交拉取请求，为更多耳机型号添加支持、修复问题，或改进界面、翻译和文档。

合并前，你需要同意将贡献用于商业用途且不参与收入分成。 [CLA 1.0 (EN)](CLA.md)

[建议支持新型号](https://github.com/kennardy/xmdial/issues/new?template=device_support.yml) · [添加设备配置文件 (RU)](docs/adding-device-support.md) · [如何参与 (EN)](.github/CONTRIBUTING.md)

## 从源代码构建（Xcode Command Line Tools、Swift 6.1 或更高版本、Python 3）

```sh
scripts/test.sh
scripts/build.sh
scripts/package.sh v1.1.0
```

本项目独立于索尼，个人和工作场景均可免费使用。

## 许可与贡献条款

[XMDial Community License 1.1 (EN)](LICENSE) · [CLA 1.0 (EN)](CLA.md) · [xmdial@icloud.com](mailto:xmdial@icloud.com)

此版本可在家中和工作场所免费使用。你可以按相同条款免费分发修改版，但须提供完整的对应源代码并保留作者署名。出售、提供付费访问、集成到其他产品或制作闭源衍生产品均须另行取得书面许可。

根据 CLA，贡献者保留著作权，并授权 XMDial 的创建者将其贡献用于闭源版本、付费功能和订阅服务。协议不约定支付许可费或分享收入。

以上仅为摘要，以英文全文为准。

[GitHub Issues](https://github.com/kennardy/xmdial/issues) · [SECURITY](SECURITY.md) · [CHANGELOG](CHANGELOG.md)
