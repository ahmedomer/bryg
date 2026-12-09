#!/usr/bin/env swift
// Draws the BRYG app icon: four colored squares, one per quadrant, on the light background.
//
// Usage:
//   swift scripts/generate-app-icon.swift BRYG/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png
//
// The colors match the light-mode values in the asset catalog (BlockBlue, BlockRed, BlockYellow,
// BlockGreen and AppBackground). The output is a single opaque 1024 × 1024 PNG; Xcode derives
// every other size, and the system applies the icon mask, so the image has square corners.

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

guard CommandLine.arguments.count == 2 else {
    print("usage: swift generate-app-icon.swift <output.png>")
    exit(1)
}

let size = 1024
let output = URL(fileURLWithPath: CommandLine.arguments[1])
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
let context = CGContext(
    data: nil,
    width: size,
    height: size,
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: colorSpace,
    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
)!

func color(_ hex: UInt32) -> CGColor {
    let red = CGFloat((hex >> 16) & 0xFF) / 255
    let green = CGFloat((hex >> 8) & 0xFF) / 255
    let blue = CGFloat(hex & 0xFF) / 255
    return CGColor(colorSpace: colorSpace, components: [red, green, blue, 1])!
}

// Background.
context.setFillColor(color(0xF6F5F2))
context.fill(CGRect(x: 0, y: 0, width: size, height: size))

// Four squares, centered, with a small corner radius.
let tile: CGFloat = 272
let gap: CGFloat = 20
let radius: CGFloat = 12
let origin = (CGFloat(size) - (tile * 2 + gap)) / 2

// Core Graphics puts the origin at the bottom-left, so row 1 is the top row.
let squares: [(column: Int, row: Int, hex: UInt32)] = [
    (0, 1, 0x4A7BD8),  // blue, top-left
    (1, 1, 0xE5604D),  // red, top-right
    (0, 0, 0xF2B630),  // yellow, bottom-left
    (1, 0, 0x3FA672),  // green, bottom-right
]
for square in squares {
    let rect = CGRect(
        x: origin + CGFloat(square.column) * (tile + gap),
        y: origin + CGFloat(square.row) * (tile + gap),
        width: tile,
        height: tile
    )
    context.addPath(CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil))
    context.setFillColor(color(square.hex))
    context.fillPath()
}

let destination = CGImageDestinationCreateWithURL(output as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, context.makeImage()!, nil)
guard CGImageDestinationFinalize(destination) else {
    print("Could not write \(output.path)")
    exit(1)
}
print("Wrote \(output.path)")
