import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

// Crown Lock icon: a brass combination dial with a steel shackle.
// 1024×1024, opaque, composition kept inside the watch's circular mask.

let size = 1024
let space = CGColorSpace(name: CGColorSpace.displayP3)!
let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                    space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
// Work in top-left coordinates.
ctx.translateBy(x: 0, y: CGFloat(size))
ctx.scaleBy(x: 1, y: -1)

func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: space, components: [r, g, b, a])!
}
func gradient(_ colors: [CGColor], _ locs: [CGFloat]) -> CGGradient {
    CGGradient(colorsSpace: space, colors: colors as CFArray, locations: locs)!
}

let c = CGPoint(x: 512, y: 512)

// Background: deep charcoal with a soft lift in the middle.
ctx.drawRadialGradient(gradient([rgb(0.16, 0.17, 0.21), rgb(0.05, 0.055, 0.07)], [0, 1]),
                       startCenter: CGPoint(x: 512, y: 470), startRadius: 0,
                       endCenter: c, endRadius: 700, options: [.drawsAfterEndLocation])

let dial = CGPoint(x: 512, y: 588)
let dialR: CGFloat = 250

// Shackle (drawn first so the dial covers its legs).
let shackleR: CGFloat = 150
let shackleTopY: CGFloat = 340
let shackle = CGMutablePath()
shackle.move(to: CGPoint(x: dial.x - shackleR, y: dial.y))
shackle.addLine(to: CGPoint(x: dial.x - shackleR, y: shackleTopY))
shackle.addArc(center: CGPoint(x: dial.x, y: shackleTopY), radius: shackleR,
               startAngle: .pi, endAngle: 0, clockwise: false)
shackle.addLine(to: CGPoint(x: dial.x + shackleR, y: dial.y))
ctx.saveGState()
ctx.addPath(shackle.copy(strokingWithWidth: 62, lineCap: .round, lineJoin: .round, miterLimit: 10))
ctx.clip()
ctx.drawLinearGradient(gradient([rgb(0.86, 0.89, 0.93), rgb(0.55, 0.60, 0.66), rgb(0.78, 0.82, 0.87)], [0, 0.55, 1]),
                       start: CGPoint(x: 330, y: 0), end: CGPoint(x: 694, y: 0), options: [])
ctx.restoreGState()

// Dial shadow.
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: 18), blur: 40, color: rgb(0, 0, 0, 0.55))
ctx.setFillColor(rgb(0.1, 0.1, 0.12))
ctx.fillEllipse(in: CGRect(x: dial.x - dialR, y: dial.y - dialR, width: dialR * 2, height: dialR * 2))
ctx.restoreGState()

// Brass rim.
ctx.saveGState()
ctx.addEllipse(in: CGRect(x: dial.x - dialR, y: dial.y - dialR, width: dialR * 2, height: dialR * 2))
ctx.clip()
ctx.drawLinearGradient(gradient([rgb(0.98, 0.84, 0.50), rgb(0.80, 0.60, 0.26), rgb(0.55, 0.38, 0.13)], [0, 0.5, 1]),
                       start: CGPoint(x: 0, y: dial.y - dialR), end: CGPoint(x: 0, y: dial.y + dialR), options: [])
ctx.restoreGState()

// Dark dial face.
let faceR: CGFloat = 214
ctx.saveGState()
ctx.addEllipse(in: CGRect(x: dial.x - faceR, y: dial.y - faceR, width: faceR * 2, height: faceR * 2))
ctx.clip()
ctx.drawRadialGradient(gradient([rgb(0.20, 0.21, 0.25), rgb(0.11, 0.115, 0.14)], [0, 1]),
                       startCenter: CGPoint(x: dial.x, y: dial.y - 60), startRadius: 0,
                       endCenter: dial, endRadius: faceR, options: [])
ctx.restoreGState()

// Tick marks: 40 around, every 5th long and brass.
ctx.setLineCap(.round)
for i in 0..<40 {
    let a = CGFloat(i) / 40 * 2 * .pi - .pi / 2
    let major = i % 5 == 0
    let outer = faceR - 18
    let inner = outer - (major ? 46 : 22)
    ctx.setStrokeColor(major ? rgb(0.95, 0.78, 0.42) : rgb(0.62, 0.64, 0.70, 0.75))
    ctx.setLineWidth(major ? 12 : 6)
    ctx.move(to: CGPoint(x: dial.x + cos(a) * inner, y: dial.y + sin(a) * inner))
    ctx.addLine(to: CGPoint(x: dial.x + cos(a) * outer, y: dial.y + sin(a) * outer))
    ctx.strokePath()
}

// Center knob with a grip ring.
let knobR: CGFloat = 78
ctx.saveGState()
ctx.addEllipse(in: CGRect(x: dial.x - knobR, y: dial.y - knobR, width: knobR * 2, height: knobR * 2))
ctx.clip()
ctx.drawLinearGradient(gradient([rgb(0.97, 0.83, 0.50), rgb(0.66, 0.47, 0.18)], [0, 1]),
                       start: CGPoint(x: 0, y: dial.y - knobR), end: CGPoint(x: 0, y: dial.y + knobR), options: [])
ctx.restoreGState()
ctx.setStrokeColor(rgb(0.45, 0.31, 0.10, 0.6))
ctx.setLineWidth(5)
ctx.strokeEllipse(in: CGRect(x: dial.x - 52, y: dial.y - 52, width: 104, height: 104))

// Marker: a brass triangle at the top of the rim, pointing at the dial.
let tri = CGMutablePath()
let tipY = dial.y - dialR + 30
tri.move(to: CGPoint(x: dial.x, y: tipY))
tri.addLine(to: CGPoint(x: dial.x - 34, y: tipY - 58))
tri.addLine(to: CGPoint(x: dial.x + 34, y: tipY - 58))
tri.closeSubpath()
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: 4), blur: 10, color: rgb(0, 0, 0, 0.5))
ctx.addPath(tri)
ctx.setFillColor(rgb(1.0, 0.88, 0.58))
ctx.fillPath()
ctx.restoreGState()

let image = ctx.makeImage()!
for path in CommandLine.arguments.dropFirst() {
    let url = URL(fileURLWithPath: path)
    let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, image, nil)
    CGImageDestinationFinalize(dest)
    print("wrote", path)
}
