import AppKit
let size = 1024
let image = NSImage(size: NSSize(width: size, height: size), flipped: false) { bounds in
    NSColor(srgbRed: 16/255, green: 45/255, blue: 32/255, alpha: 1).setFill()
    bounds.fill()
    let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 410, weight: .heavy), .foregroundColor: NSColor(srgbRed: 217/255, green: 249/255, blue: 157/255, alpha: 1)]
    let mark = NSAttributedString(string: "FI", attributes: attrs)
    let measured = mark.size()
    mark.draw(at: NSPoint(x: (1024-measured.width)/2-42, y: (1024-measured.height)/2))
    let arrow = NSBezierPath()
    arrow.move(to: NSPoint(x: 720, y: 700))
    arrow.line(to: NSPoint(x: 810, y: 790))
    arrow.move(to: NSPoint(x: 740, y: 790))
    arrow.line(to: NSPoint(x: 810, y: 790))
    arrow.line(to: NSPoint(x: 810, y: 720))
    arrow.lineWidth = 30; arrow.lineCapStyle = .round; arrow.lineJoinStyle = .round
    NSColor(srgbRed: 217/255, green: 249/255, blue: 157/255, alpha: 1).setStroke(); arrow.stroke()
    return true
}
guard let tiff = image.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff), let png = bitmap.representation(using: .png, properties: [:]) else { fatalError("Icon rendering failed") }
try png.write(to: URL(fileURLWithPath: "Assets.xcassets/AppIcon.appiconset/AppIcon.png"))
