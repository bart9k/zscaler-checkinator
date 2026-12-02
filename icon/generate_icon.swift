import AppKit

let sizes: [(Int, String)] = [
    (16, "icon_16x16.png"),
    (32, "icon_16x16@2x.png"),
    (32, "icon_32x32.png"),
    (64, "icon_32x32@2x.png"),
    (128, "icon_128x128.png"),
    (256, "icon_128x128@2x.png"),
    (256, "icon_256x256.png"),
    (512, "icon_256x256@2x.png"),
    (512, "icon_512x512.png"),
    (1024, "icon_512x512@2x.png"),
]

let outputDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.iconset"
try? FileManager.default.createDirectory(atPath: outputDir, withIntermediateDirectories: true)

func drawIcon(size: Int) -> NSBitmapImageRep {
    let dim = size
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: dim,
        pixelsHigh: dim,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        fatalError("Could not create bitmap rep for size \(size)")
    }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

    let dimF = CGFloat(dim)
    let fullRect = NSRect(x: 0, y: 0, width: dimF, height: dimF)
    let cornerRadius = dimF * 0.18
    NSBezierPath(roundedRect: fullRect, xRadius: cornerRadius, yRadius: cornerRadius).addClip()

    let leftRect = NSRect(x: 0, y: 0, width: dimF / 2, height: dimF)
    let rightRect = NSRect(x: dimF / 2, y: 0, width: dimF / 2, height: dimF)

    NSColor.systemGreen.setFill()
    leftRect.fill()
    NSColor.systemRed.setFill()
    rightRect.fill()

    let text = "Z" as NSString
    let font = NSFont.boldSystemFont(ofSize: dimF * 0.55)
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: NSColor.white
    ]
    let textSize = text.size(withAttributes: attrs)
    let textRect = NSRect(
        x: (dimF - textSize.width) / 2,
        y: (dimF - textSize.height) / 2 - dimF * 0.03,
        width: textSize.width,
        height: textSize.height
    )
    text.draw(in: textRect, withAttributes: attrs)

    NSGraphicsContext.restoreGraphicsState()
    return rep
}

for (size, filename) in sizes {
    let rep = drawIcon(size: size)
    guard let pngData = rep.representation(using: .png, properties: [:]) else {
        fatalError("Could not create PNG data for \(filename)")
    }
    let path = (outputDir as NSString).appendingPathComponent(filename)
    try pngData.write(to: URL(fileURLWithPath: path))
    print("Wrote \(path)")
}
