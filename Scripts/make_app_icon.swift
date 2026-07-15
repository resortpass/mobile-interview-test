import AppKit
import UniformTypeIdentifiers

// Renders the ResortPass Search app icon: a thin-line white magnifying
// glass over a layered, water-like blue gradient. Outputs the light,
// dark, and tinted (grayscale) 1024x1024 variants Xcode expects.

let canvas: CGFloat = 1024

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: alpha
    )
}

func makeContext() -> CGContext {
    let ctx = CGContext(
        data: nil, width: Int(canvas), height: Int(canvas),
        bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
    )!
    // Flip so y grows downward, matching design coordinates.
    ctx.translateBy(x: 0, y: canvas)
    ctx.scaleBy(x: 1, y: -1)
    ctx.setAllowsAntialiasing(true)
    ctx.interpolationQuality = .high
    return ctx
}

func save(_ ctx: CGContext, to path: String) {
    let image = ctx.makeImage()!
    let url = URL(fileURLWithPath: path) as CFURL
    let dest = CGImageDestinationCreateWithURL(url, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, image, nil)
    CGImageDestinationFinalize(dest)
    print("wrote \(path)")
}

struct Palette {
    let gradientStops: [(CGColor, CGFloat)]
    let waveAlpha: CGFloat
    let glyph: CGColor
}

func drawIcon(_ ctx: CGContext, palette: Palette) {
    // MARK: Background — diagonal ocean gradient
    let colors = palette.gradientStops.map { $0.0 } as CFArray
    let locations = palette.gradientStops.map { $0.1 }
    let gradient = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!,
        colors: colors, locations: locations
    )!
    ctx.drawLinearGradient(
        gradient,
        start: CGPoint(x: 0, y: 0),
        end: CGPoint(x: canvas * 0.55, y: canvas),
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )

    // MARK: Water — soft layered wave bands sweeping across
    func waveBand(baseY: CGFloat, amplitude: CGFloat, phase: CGFloat, alpha: CGFloat) {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -2, y: baseY))
        let steps = 48
        for i in 1...steps {
            let x = CGFloat(i) / CGFloat(steps) * (canvas + 4) - 2
            let y = baseY + sin((x / canvas) * .pi * 2.2 + phase) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.addLine(to: CGPoint(x: canvas + 2, y: canvas + 2))
        path.addLine(to: CGPoint(x: -2, y: canvas + 2))
        path.closeSubpath()
        ctx.addPath(path)
        ctx.setFillColor(rgb(0xFFFFFF, alpha))
        ctx.fillPath()
    }
    waveBand(baseY: 300, amplitude: 46, phase: 0.6, alpha: palette.waveAlpha * 0.55)
    waveBand(baseY: 500, amplitude: 56, phase: 2.4, alpha: palette.waveAlpha * 0.75)
    waveBand(baseY: 700, amplitude: 50, phase: 4.6, alpha: palette.waveAlpha)
    waveBand(baseY: 880, amplitude: 42, phase: 6.2, alpha: palette.waveAlpha * 0.8)

    // MARK: Magnifying glass — thin white lines, rounded joins
    let center = CGPoint(x: 468, y: 448)
    let radius: CGFloat = 238
    let line: CGFloat = 26

    ctx.setStrokeColor(palette.glyph)
    ctx.setLineWidth(line)
    ctx.setLineCap(.round)

    // Soft drop shadow so the glyph reads over the light gradient corner.
    ctx.setShadow(
        offset: CGSize(width: 0, height: -10),
        blur: 34,
        color: rgb(0x06264F, 0.35)
    )

    // Lens
    ctx.strokeEllipse(in: CGRect(
        x: center.x - radius, y: center.y - radius,
        width: radius * 2, height: radius * 2
    ))

    // Handle at 45°, starting just off the rim
    let angle = CGFloat.pi / 4
    let start = CGPoint(
        x: center.x + cos(angle) * (radius + line * 0.9),
        y: center.y + sin(angle) * (radius + line * 0.9)
    )
    let end = CGPoint(
        x: center.x + cos(angle) * (radius + 240),
        y: center.y + sin(angle) * (radius + 240)
    )
    ctx.move(to: start)
    ctx.addLine(to: end)
    ctx.strokePath()

    ctx.setShadow(offset: .zero, blur: 0, color: nil)

    // MARK: Inside the lens — a thin wave line, water seen through glass
    ctx.saveGState()
    let innerRadius = radius - line * 1.7
    ctx.addEllipse(in: CGRect(
        x: center.x - innerRadius, y: center.y - innerRadius,
        width: innerRadius * 2, height: innerRadius * 2
    ))
    ctx.clip()

    // Waves end inside the lens with round caps rather than being cut
    // flat by the clip, so both tips read as deliberate line ends.
    func lensWave(offsetY: CGFloat, halfSpan: CGFloat, alpha: CGFloat, width: CGFloat) {
        let path = CGMutablePath()
        let y0 = center.y + offsetY
        let span = innerRadius * halfSpan
        let steps = 40
        for i in 0...steps {
            let x = center.x - span + CGFloat(i) / CGFloat(steps) * span * 2
            let y = y0 + sin((x - center.x) / innerRadius * .pi * 1.15 + 0.4) * 26
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        ctx.addPath(path)
        ctx.setStrokeColor(palette.glyph.copy(alpha: alpha)!)
        ctx.setLineWidth(width)
        ctx.strokePath()
    }
    lensWave(offsetY: 28, halfSpan: 0.78, alpha: 0.85, width: 16)
    lensWave(offsetY: 92, halfSpan: 0.62, alpha: 0.45, width: 14)
    ctx.restoreGState()
}

let outDir = CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : FileManager.default.currentDirectoryPath

// Light: sunlit tropical water, light aqua into deep ocean navy.
let light = Palette(
    gradientStops: [
        (rgb(0x72DBEF), 0.0),
        (rgb(0x2FA8DC), 0.34),
        (rgb(0x1B72CB), 0.66),
        (rgb(0x0A337A), 1.0),
    ],
    waveAlpha: 0.10,
    glyph: rgb(0xFFFFFF)
)

// Dark: the same ocean at night, deeper and quieter.
let dark = Palette(
    gradientStops: [
        (rgb(0x1E5D8F), 0.0),
        (rgb(0x14406F), 0.4),
        (rgb(0x0B2450), 0.72),
        (rgb(0x050F2C), 1.0),
    ],
    waveAlpha: 0.07,
    glyph: rgb(0xFFFFFF)
)

// Tinted: grayscale for the system tint to colorize.
let tinted = Palette(
    gradientStops: [
        (rgb(0x3A3A3A), 0.0),
        (rgb(0x232323), 0.5),
        (rgb(0x0E0E0E), 1.0),
    ],
    waveAlpha: 0.06,
    glyph: rgb(0xFFFFFF)
)

for (name, palette) in [("icon-light", light), ("icon-dark", dark), ("icon-tinted", tinted)] {
    let ctx = makeContext()
    drawIcon(ctx, palette: palette)
    save(ctx, to: "\(outDir)/\(name).png")
}
