import Foundation

extension DeviceProfile {
    static let xm6 = DeviceProfile(model:"WH-1000XM6",support:.official,
        features:[.gestures,.sensor,.noise,.speech,.dsee,.modes,.equalizer,.sources,.power,.battery,.statistics,.spatial],
        adapter:XM6Protocol())
}

struct XM6Protocol: DeviceProtocol {
    let service: [UInt8] = [0x95,0x6C,0x7B,0x26,0xD4,0x9A,0x4B,0xA8,0xB0,0x3F,0xB1,0x7D,0x39,0x3C,0xB6,0xE2]
    let setup: [Playback.Command] = [
        (12,[0,0]),(12,[6,0]),(14,[0xf2,0]),(12,[0xf6,1]),(12,[0x22,0]),
        (12,[0x66,0x19]),(12,[0xf6,0x0c]),(12,[0xe6,1]),(12,HardwareOff.read),(12,[0xc4,1,0])
    ] + Playback.queries

    // Запрашиваем только при открытии диагностики. Не принимаем имя или серийный номер.
    static let firmwareQuery: [UInt8] = [4,2]
    func firmware(from packet: Packet) -> String? {
        let bytes = packet.body
        guard packet.kind == 12, bytes.count >= 4, bytes.starts(with:[5,2]),
              Int(bytes[2]) == bytes.count - 3 else { return nil }
        let value = String(decoding:bytes.dropFirst(3),as:UTF8.self)
        return Version(value) == nil ? nil : value
    }
}
