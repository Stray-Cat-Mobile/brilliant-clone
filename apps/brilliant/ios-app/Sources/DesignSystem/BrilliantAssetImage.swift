import SwiftUI
import UIKit

// MARK: - Extracted Asset Catalog Loader
// Evidence: apps/brilliant/analysis/decompiled/assets-car-index.txt (427 imagesets)
public struct BrilliantAssetImage: View {
    public let name: String
    public let fallbackSystemName: String
    public var renderingMode: Image.TemplateRenderingMode?

    public init(
        _ name: String,
        fallbackSystemName: String = "sparkles",
        renderingMode: Image.TemplateRenderingMode? = nil
    ) {
        self.name = name
        self.fallbackSystemName = fallbackSystemName
        self.renderingMode = renderingMode
    }

    public var body: some View {
        if let uiImage = UIImage(named: name) {
            Image(uiImage: uiImage)
                .renderingMode(renderingMode)
                .resizable()
                .scaledToFit()
        } else {
            Image(systemName: fallbackSystemName)
                .resizable()
                .scaledToFit()
        }
    }
}
