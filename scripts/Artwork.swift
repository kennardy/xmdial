import AppKit

// Векторный мастер. Координаты значка приложения и шаблона меню 0…1024.
func color(_ hex: Int, _ alpha: Double = 1) -> NSColor {
    NSColor(srgbRed:CGFloat((hex >> 16) & 255) / 255,green:CGFloat((hex >> 8) & 255) / 255,
            blue:CGFloat(hex & 255) / 255,alpha:alpha)
}
func draw(_ menu: Bool) {
    if !menu {
        let plate = NSBezierPath(roundedRect:NSRect(x:100,y:100,width:824,height:824),xRadius:192,yRadius:192)
        NSGraphicsContext.saveGraphicsState()
        let shadow = NSShadow()
        shadow.shadowBlurRadius = 27; shadow.shadowOffset = .init(width:0,height:-16)
        shadow.shadowColor = color(0x001420,0.44); shadow.set()
        color(0x112A32).setFill(); plate.fill()
        NSGraphicsContext.restoreGraphicsState()
        NSGradient(colors:[color(0x07121F),color(0x0F2935),color(0x28555C)])!.draw(in:plate,angle:76)
        plate.lineWidth = 6; color(0xAAFFF2,0.24).setStroke(); plate.stroke()
        NSGraphicsContext.saveGraphicsState()
        plate.addClip()
        NSGradient(starting:color(0x51F6DB,0.19),ending:color(0x0D5262,0))!
            .draw(in:plate,relativeCenterPosition:NSPoint(x:-0.35,y:0.65))
        NSGraphicsContext.restoreGraphicsState()
    }
    let arch = NSBezierPath()
    arch.move(to:NSPoint(x:253,y:406))
    arch.line(to:NSPoint(x:253,y:526))
    arch.curve(to:NSPoint(x:512,y:785),controlPoint1:NSPoint(x:253,y:672),controlPoint2:NSPoint(x:365,y:785))
    arch.curve(to:NSPoint(x:771,y:526),controlPoint1:NSPoint(x:659,y:785),controlPoint2:NSPoint(x:771,y:672))
    arch.line(to:NSPoint(x:771,y:406))
    arch.lineWidth = menu ? 57 : 54; arch.lineCapStyle = .round
    (menu ? NSColor.black : color(0xDCFFF9)).setStroke(); arch.stroke()
    for x:CGFloat in [222,666] {
        let cup = NSBezierPath(roundedRect:NSRect(x:x,y:265,width:136,height:214),xRadius:58,yRadius:58)
        if menu { NSColor.black.setFill(); cup.fill() }
        else {
            NSGradient(starting:color(0x5DD7CF),ending:color(0xECFFF8))!.draw(in:cup,angle:80)
            cup.lineWidth = 4; color(0xF5FFFE,0.4).setStroke(); cup.stroke()
        }
    }
    for (i,h) in [97,253,152].enumerated() {
        let rect = NSRect(x:410 + 76*i,y:430-h/2,width:52,height:h)
        let bar = NSBezierPath(roundedRect:rect,xRadius:26,yRadius:26)
        if menu { NSColor.black.setFill(); bar.fill() }
        else { NSGradient(starting:color(0x18C6B3),ending:color(0x85FFE0))!.draw(in:bar,angle:90) }
    }
}
func render(_ size: Int, _ path: String, menu: Bool = false) throws {
    let image = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:size,pixelsHigh:size,bitsPerSample:8,
        samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
    let ctx = NSGraphicsContext(bitmapImageRep:image)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = ctx
    let scale = CGFloat(size) / (menu ? 660 : 1024)
    ctx.cgContext.scaleBy(x:scale,y:scale)
    if menu { ctx.cgContext.translateBy(x:-182,y:-193) }
    draw(menu)
    NSGraphicsContext.restoreGraphicsState()
    try image.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:path))
}
try FileManager.default.createDirectory(atPath:".build/XMDial.iconset",withIntermediateDirectories:true)
for size in [16,32,128,256,512] {
    for multiplier in [1,2] {
        let filename = "icon_\(size)x\(size)" + (multiplier == 2 ? "@2x" : "") + ".png"
        try render(size*multiplier,".build/XMDial.iconset/" + filename)
    }
}
try render(64,"Sources/Resources/MenuTemplate.png",menu:true)
