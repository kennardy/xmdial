# Сторонние материалы

XMDial собирается из исходников Swift и C++ этого репозитория и использует системные фреймворки macOS. В сборку не включаются Sony SDK, прошивки, шрифты или бинарники сторонних клиентов. Системные символы загружаются через AppKit и SwiftUI. Графика значка создана в `scripts/Artwork.swift`.

## Справочные материалы MIT

Формат кадров, номера команд, значения полей и порядок обмена сверялись с документацией и реализациями следующих проектов. Сохраняем их уведомления целиком. Условия MIT продолжают действовать для соответствующих сторонних материалов.

### [SonyHeadphonesClient / libmdr](https://github.com/mos9527/SonyHeadphonesClient/tree/6d6296ad48e02d58a9d1eb65a6f546a3a8069824/libmdr)

```text
MIT License

Copyright (c) 2026 mos9527, Amr Satrio and other contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

```

### [XM6 Control](https://github.com/ruimartins23/xm6-control/tree/fcebe59ce0d2754b3c2235935a020aaa25627021)

```text
MIT License

Copyright (c) 2026 Rui Martins

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

```

## Другие источники

При исследовании поведения существующих приложений изучались [Sony Audio](https://github.com/shellingtonshreyas/xm6-macos-controller/tree/1d2e60dc36b6643ba5c29e15c9855401090197af) (GPLv3) и [Octo Player](https://github.com/winters27/octo-player/tree/912e39292bdd12fe728ada70afa8b90e1ac9a341) (PolyForm). Их исходники и ресурсы не поставляются с XMDial. Нельзя переносить код из этих проектов в XMDial без проверки прав и совместимости.

Исходные ориентиры автономности приведены в [руководстве Sony](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001856818.html). Принцип уведомлений AVRCP описан в [спецификации Bluetooth SIG](https://www.bluetooth.com/specifications/specs/audio-video-remote-control-profile-1-6-3/). Названия устройств и программ принадлежат их владельцам. Проект не связан с Sony и не одобрен ею.

## Датчик движения Sony Head Tracker

Для поиска датчика, чтения HID, фильтрации и центрирования используются компоненты [Sony Head Tracker](https://github.com/NicholasSlattery/sony-head-tracker/tree/602bde785541b80d6e4bbafa48b01adab95ca967). Перечень исходных файлов и контрольные суммы находятся в `Vendor/SonyHeadTracker/SHA256SUMS`. При сборке патч `Sources/Spatial/Native/SensorOnly.patch` ограничивает IOHIDManager датчиком Sony WH-1000XM6 (VID 054c, PID 0f8a, страница 0x20, тип 0xe1) до открытия устройства и убирает запрос на глобальное наблюдение за вводом. Патч также настраивает питание датчика, отправку данных и интервал в одном HID-отчёте с проверкой маркера и чтением результата. Систему журналирования заменяет пустой обработчик в `Sources/Spatial/Native/QuietLog.cpp`. Сетевой мост, перезапуск Bluetooth и фоновый поток тишины из внешнего проекта не используются.

~~~text
MIT License

Copyright (c) 2026 Nicholas Slattery and the Sony Head Tracker contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.

~~~
