import SwiftUI
import Testing
@testable import Poppy

@MainActor
struct PoppyStyleTests {
    @Test func defaultStyleUsesLiquidGlass() {
        guard case .glass = PoppyStyle().surface else {
            Issue.record("The default style should use Liquid Glass")
            return
        }
    }

    @Test func plainStylePreservesContentSize() throws {
        let content = Color.clear.frame(width: 40, height: 24)
        let image = try #require(ImageRenderer(content: PoppyStyle.plain.apply(to: content)).cgImage)

        #expect(image.width == 40)
        #expect(image.height == 24)
    }

    @Test func fillUsesThePaddedBoundsAndRespectsTheCornerRadius() throws {
        let style = PoppyStyle(surface: .fill(AnyShapeStyle(Color.red)), padding: 8, cornerRadius: 12)
        let content = Color.clear.frame(width: 40, height: 24)
        let image = try #require(ImageRenderer(content: style.apply(to: content)).cgImage)

        #expect(image.width == 56)
        #expect(image.height == 40)
        #expect(try alpha(in: image, x: 28, y: 3) == 255)
        #expect(try alpha(in: image, x: 0, y: 0) == 0)
    }

    private func alpha(in image: CGImage, x pixelX: Int, y pixelY: Int) throws -> UInt8 {
        let pixel = try #require(image.cropping(to: CGRect(x: pixelX, y: pixelY, width: 1, height: 1)))
        let context = try #require(CGContext(
            data: nil,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
        ))
        context.draw(pixel, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        let data = try #require(context.data)
        return data.load(fromByteOffset: 3, as: UInt8.self)
    }
}
