// Desenha o ícone do Cafezinho e gera AppIcon.icns.
// O build.sh roda este script sozinho quando o desenho muda.

import Cocoa

func color(_ hex: Int, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

// Coordenadas numa tela de 1024x1024, com origem embaixo à esquerda.
func draw() {
    let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824),
                            xRadius: 186, yRadius: 186)
    NSGradient(starting: color(0x3B2016), ending: color(0x8A5433))!.draw(in: tile, angle: 90)

    let cream = color(0xFFF4E2)

    // Pires
    cream.setFill()
    NSBezierPath(roundedRect: NSRect(x: 262, y: 262, width: 460, height: 44),
                 xRadius: 22, yRadius: 22).fill()

    // Alça
    let handle = NSBezierPath(ovalIn: NSRect(x: 606, y: 412, width: 150, height: 150))
    handle.lineWidth = 44
    cream.setStroke()
    handle.stroke()

    // Xícara
    let cup = NSBezierPath()
    cup.move(to: NSPoint(x: 312, y: 600))
    cup.line(to: NSPoint(x: 672, y: 600))
    cup.line(to: NSPoint(x: 672, y: 500))
    cup.curve(to: NSPoint(x: 512, y: 336),
              controlPoint1: NSPoint(x: 672, y: 400), controlPoint2: NSPoint(x: 606, y: 336))
    cup.line(to: NSPoint(x: 472, y: 336))
    cup.curve(to: NSPoint(x: 312, y: 500),
              controlPoint1: NSPoint(x: 378, y: 336), controlPoint2: NSPoint(x: 312, y: 400))
    cup.close()
    cup.lineJoinStyle = .round
    cup.lineWidth = 28
    cup.fill()
    cup.stroke()

    // Vapor
    color(0xFFB65C).setStroke()
    for x in [412, 492, 572] as [CGFloat] {
        let steam = NSBezierPath()
        steam.move(to: NSPoint(x: x, y: 664))
        steam.curve(to: NSPoint(x: x, y: 804),
                    controlPoint1: NSPoint(x: x - 56, y: 716), controlPoint2: NSPoint(x: x + 56, y: 752))
        steam.lineWidth = 30
        steam.lineCapStyle = .round
        steam.stroke()
    }
}

func png(size: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let scale = NSAffineTransform()
    scale.scale(by: CGFloat(size) / 1024)
    scale.concat()
    draw()
    NSGraphicsContext.current?.flushGraphics()
    return rep.representation(using: .png, properties: [:])!
}

let iconset = FileManager.default.temporaryDirectory
    .appendingPathComponent("Cafezinho-\(UUID().uuidString).iconset")
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)

for points in [16, 32, 128, 256, 512] {
    try png(size: points).write(to: iconset.appendingPathComponent("icon_\(points)x\(points).png"))
    try png(size: points * 2).write(to: iconset.appendingPathComponent("icon_\(points)x\(points)@2x.png"))
}

let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconset.path, "-o", "AppIcon.icns"]
try iconutil.run()
iconutil.waitUntilExit()
try? FileManager.default.removeItem(at: iconset)
guard iconutil.terminationStatus == 0 else {
    print("Falhou ao gerar o ícone")
    exit(1) // faz o build.sh parar
}
print("Pronto: AppIcon.icns")
