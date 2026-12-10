#!/usr/bin/env swift  // Lays out the App Store screenshots: a headline on a brand-colored background, with a real
// capture of the app in a device frame.
//
// Usually run by scripts/app-store-screenshots.sh, which captures the screens first. On its own:
//   swift scripts/app-store-screenshots.swift <captures-folder> <output-folder>
//
// The captures come from the AppStoreScreenshots UI tests, which save `iphone-*.png` from the
// iPhone 6.9" simulator and `ipad-*.png` from the iPad 13" simulator. The output is one opaque PNG
// per capture, at the size App Store Connect expects: 1320 × 2868 for iPhone and 2064 × 2752 for iPad.

import AppKit
import ImageIO
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Content

/// One screenshot: which capture it shows, its background and its words.
struct Slide {
    let capture: String
    let background: Color
    let isLightBackground: Bool
    let eyebrow: String
    let headline: String
    let subheadline: String
}

func hex(_ value: UInt32) -> Color {
    Color(
        red: Double((value >> 16) & 0xFF) / 255,
        green: Double((value >> 8) & 0xFF) / 255,
        blue: Double(value & 0xFF) / 255
    )
}

// The block colors from the asset catalog, slightly deepened so white text and the light app
// screens stand out against them.
let slides = [
    Slide(
        capture: "1-play", background: hex(0x3D6CC8), isLightBackground: false, eyebrow: "Blue · Red · Yellow · Green",
        headline: "Sort the\ncolors.", subheadline: "Slide every block into its corner."),
    Slide(
        capture: "2-boards", background: hex(0xD9523F), isLightBackground: false, eyebrow: "Five boards",
        headline: "Start small.\nGo big.", subheadline: "From a quick 4×4 to the classic 16×16."),
    Slide(
        capture: "3-close", background: hex(0xF2B630), isLightBackground: true, eyebrow: "Swipe or tap",
        headline: "Every move\ncounts.", subheadline: "Slide one block, or push a whole line."),
    Slide(
        capture: "4-win", background: hex(0x349663), isLightBackground: false, eyebrow: "Fewest moves wins",
        headline: "Beat your\nbest.", subheadline: "Your best score is kept for every board."),
    Slide(
        capture: "5-dark", background: hex(0x0F0F11), isLightBackground: false, eyebrow: "No ads · No accounts",
        headline: "Just you and\n255 blocks.", subheadline: "Calm, private and fully offline."),
]

// MARK: - Devices

/// Canvas size and device frame proportions for one App Store device class.
struct Device {
    let prefix: String
    let canvas: CGSize
    /// Width of the device, as a fraction of the canvas width.
    let deviceWidth: CGFloat
    /// Bezel thickness, as a fraction of the device width.
    let bezel: CGFloat
    /// Screen corner radius, as a fraction of the screen width.
    let screenRadius: CGFloat
    let hasDynamicIsland: Bool
    /// Headline size, as a fraction of the canvas width.
    let headlineSize: CGFloat
    /// Top of the device, as a fraction of the canvas height. The device runs off the bottom edge.
    let deviceTop: CGFloat
}

let devices = [
    Device(
        prefix: "iphone", canvas: CGSize(width: 1320, height: 2868), deviceWidth: 0.76, bezel: 0.028,
        screenRadius: 0.14, hasDynamicIsland: true, headlineSize: 0.112, deviceTop: 0.31),
    Device(
        prefix: "ipad", canvas: CGSize(width: 2064, height: 2752), deviceWidth: 0.86, bezel: 0.02,
        screenRadius: 0.035, hasDynamicIsland: false, headlineSize: 0.078, deviceTop: 0.29),
]

// MARK: - Layout

/// A real screen in a simple device frame, with the Dynamic Island on iPhone.
struct DeviceFrame: View {
    let screen: NSImage
    let device: Device
    let width: CGFloat

    var body: some View {
        let bezel = width * device.bezel
        let screenWidth = width - bezel * 2
        let screenHeight = screenWidth * screen.size.height / screen.size.width
        let screenRadius = screenWidth * device.screenRadius
        let frameRadius = screenRadius + bezel

        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: frameRadius, style: .continuous)
                .fill(Color(white: 0.06))
                .overlay {
                    RoundedRectangle(cornerRadius: frameRadius, style: .continuous)
                        .strokeBorder(Color(white: 0.32), lineWidth: max(2, bezel * 0.14))
                }
            Image(nsImage: screen)
                .resizable()
                .interpolation(.high)
                .frame(width: screenWidth, height: screenHeight)
                .clipShape(RoundedRectangle(cornerRadius: screenRadius, style: .continuous))
                .padding(bezel)
            if device.hasDynamicIsland {
                Capsule()
                    .fill(.black)
                    .frame(width: screenWidth * 0.29, height: screenWidth * 0.085)
                    .padding(.top, bezel + screenWidth * 0.026)
            }
        }
        .frame(width: width, height: screenHeight + bezel * 2)
        .shadow(color: .black.opacity(0.28), radius: width * 0.05, y: width * 0.03)
    }
}

/// Oversized squares from the BRYG mark, drifting behind the device.
struct Backdrop: View {
    let slide: Slide
    let canvas: CGSize

    var body: some View {
        let side = canvas.width * 0.62
        let tint: Color = slide.isLightBackground ? .black : .white
        ZStack {
            slide.background
            RoundedRectangle(cornerRadius: side * 0.06, style: .continuous)
                .fill(tint.opacity(0.1))
                .frame(width: side, height: side)
                .rotationEffect(.degrees(-12))
                .offset(x: canvas.width * 0.42, y: -canvas.height * 0.06)
            RoundedRectangle(cornerRadius: side * 0.06, style: .continuous)
                .fill(tint.opacity(0.07))
                .frame(width: side * 0.8, height: side * 0.8)
                .rotationEffect(.degrees(9))
                .offset(x: -canvas.width * 0.46, y: canvas.height * 0.3)
        }
        .frame(width: canvas.width, height: canvas.height)
        .clipped()
    }
}

struct Screenshot: View {
    let slide: Slide
    let device: Device
    let screen: NSImage

    var body: some View {
        let canvas = device.canvas
        let margin = canvas.width * 0.085
        let headline = canvas.width * device.headlineSize
        let ink: Color = slide.isLightBackground ? hex(0x141414) : .white

        ZStack(alignment: .topLeading) {
            Backdrop(slide: slide, canvas: canvas)

            VStack(alignment: .leading, spacing: headline * 0.28) {
                Text(slide.eyebrow.uppercased())
                    .font(.system(size: headline * 0.2, weight: .bold))
                    .tracking(headline * 0.04)
                    .foregroundStyle(ink.opacity(0.72))
                Text(slide.headline)
                    .font(.system(size: headline, weight: .heavy))
                    .tracking(-headline * 0.025)
                    .lineSpacing(-headline * 0.12)
                    .foregroundStyle(ink)
                    .fixedSize()
                Text(slide.subheadline)
                    .font(.system(size: headline * 0.34, weight: .medium))
                    .foregroundStyle(ink.opacity(0.82))
            }
            .padding(.leading, margin)
            .padding(.top, canvas.height * 0.06)

            DeviceFrame(screen: screen, device: device, width: canvas.width * device.deviceWidth)
                .frame(width: canvas.width)
                .offset(y: canvas.height * device.deviceTop)
        }
        .frame(width: canvas.width, height: canvas.height, alignment: .topLeading)
        .clipped()
        .environment(\.colorScheme, slide.isLightBackground ? .light : .dark)
    }
}

// MARK: - Rendering

/// Renders a view at exactly `size` pixels and writes it as an opaque PNG.
@MainActor
func write(_ view: some View, size: CGSize, to url: URL) throws {
    let renderer = ImageRenderer(content: view.frame(width: size.width, height: size.height))
    renderer.scale = 1
    guard let image = renderer.cgImage else { throw RenderError.render(url.lastPathComponent) }

    // App Store Connect rejects screenshots with an alpha channel, so flatten onto an opaque context.
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    guard
        let context = CGContext(
            data: nil, width: Int(size.width), height: Int(size.height), bitsPerComponent: 8, bytesPerRow: 0,
            space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue),
        let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)
    else { throw RenderError.write(url.path) }
    context.draw(image, in: CGRect(origin: .zero, size: size))
    CGImageDestinationAddImage(destination, context.makeImage()!, nil)
    guard CGImageDestinationFinalize(destination) else { throw RenderError.write(url.path) }
}

enum RenderError: Error {
    case render(String)
    case write(String)
}

guard CommandLine.arguments.count == 3 else {
    print("usage: swift app-store-screenshots.swift <captures-folder> <output-folder>")
    exit(1)
}
let captures = URL(fileURLWithPath: CommandLine.arguments[1])
let output = URL(fileURLWithPath: CommandLine.arguments[2])
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)

try MainActor.assumeIsolated {
    for device in devices {
        for slide in slides {
            let name = "\(device.prefix)-\(slide.capture).png"
            guard let screen = NSImage(contentsOf: captures.appendingPathComponent(name)) else {
                print("Skipped \(name): no capture")
                continue
            }
            let url = output.appendingPathComponent(name)
            try write(Screenshot(slide: slide, device: device, screen: screen), size: device.canvas, to: url)
            print("Wrote \(url.path)")
        }
    }
}
