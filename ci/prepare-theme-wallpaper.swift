// Resize/crop generated artwork uniformly; never treat enlargement as new detail.
// Usage: swift ci/prepare-theme-wallpaper.swift input.png output.jpg [focalX]
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

guard CommandLine.arguments.count >= 3 else { fatalError("Expected input and output paths") }
let input = URL(fileURLWithPath: CommandLine.arguments[1])
let output = URL(fileURLWithPath: CommandLine.arguments[2])
let focalX = min(1, max(0, Double(CommandLine.arguments.dropFirst(3).first ?? "0.5") ?? 0.5))
guard let source = CGImageSourceCreateWithURL(input as CFURL, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil),
      let space = CGColorSpace(name: CGColorSpace.sRGB),
      let context = CGContext(data: nil, width: 1290, height: 2796, bitsPerComponent: 8, bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { fatalError("Cannot decode wallpaper") }
let scale = max(1290 / Double(image.width), 2796 / Double(image.height))
let width = Double(image.width) * scale, height = Double(image.height) * scale
context.interpolationQuality = .high
context.draw(image, in: CGRect(x: -(width - 1290) * focalX, y: -(height - 2796) / 2, width: width, height: height))
guard let result = context.makeImage(),
      let destination = CGImageDestinationCreateWithURL(output as CFURL, UTType.jpeg.identifier as CFString, 1, nil) else { fatalError("Cannot encode wallpaper") }
CGImageDestinationAddImage(destination, result, [kCGImageDestinationLossyCompressionQuality: 0.94] as CFDictionary)
guard CGImageDestinationFinalize(destination) else { fatalError("Cannot save wallpaper") }
print("1290 × 2796 sRGB JPEG; uniform scale \(scale); native input \(image.width) × \(image.height)")
