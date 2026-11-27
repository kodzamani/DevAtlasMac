import AppKit
import SwiftUI

/// Displays a coding agent's brand icon inside a rounded tile, falling back to a two-letter monogram.
struct AgentMonogram: View {
    let agent: CodingAgent
    var size: CGFloat = 24
    var dimmed = false

    private enum IconStyle {
        case tinted(Color)
        case monochrome
        case multicolor(tileTint: Color)
    }

    private struct IconSpec {
        let assetName: String
        let style: IconStyle
        var scale: CGFloat = 0.62
    }

    private var iconSpec: IconSpec? {
        switch agent.id {
        case "claude":
            IconSpec(assetName: "agent-claude", style: .tinted(Color(hex: "D97757")), scale: 0.64)
        case "opencode":
            IconSpec(assetName: "agent-opencode", style: .monochrome, scale: 0.58)
        case "antigravity":
            IconSpec(assetName: "agent-antigravity", style: .multicolor(tileTint: Color(hex: "4285F4")), scale: 0.62)
        case "codex":
            IconSpec(assetName: "agent-codex", style: .monochrome, scale: 0.62)
        case "gemini":
            IconSpec(assetName: "agent-gemini", style: .multicolor(tileTint: Color(hex: "3186FF")), scale: 0.64)
        case "qwen":
            IconSpec(assetName: "agent-qwen", style: .tinted(Color(hex: "615CED")), scale: 0.64)
        case "cursor":
            IconSpec(assetName: "agent-cursor", style: .monochrome, scale: 0.62)
        case "copilot":
            IconSpec(assetName: "agent-copilot", style: .monochrome, scale: 0.66)
        case "amp":
            IconSpec(assetName: "agent-amp", style: .tinted(Color(hex: "F34E3F")), scale: 0.60)
        case "aider":
            IconSpec(assetName: "agent-aider", style: .tinted(Color(hex: "16A34A")), scale: 0.64)
        default:
            nil
        }
    }

    private var letters: String {
        let words = agent.name.split(separator: " ")
        if words.count > 1 { return String(words.prefix(2).compactMap(\.first)) }
        return String(agent.name.prefix(2))
    }

    private var fallbackTint: Color {
        let palette: [Color] = [.orange, .blue, .purple, .teal, .green, .pink, .indigo, .mint, .brown, .cyan]
        let seed = agent.id.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return palette[seed % palette.count]
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)

        if let spec = iconSpec, NSImage(named: spec.assetName) != nil {
            iconView(for: spec)
                .frame(width: size, height: size)
                .background(tileBackground(for: spec.style), in: shape)
                .accessibilityHidden(true)
        } else {
            Text(letters)
                .font(.system(size: size * 0.42, weight: .bold, design: .rounded))
                .foregroundStyle(dimmed ? Color.daMutedText : fallbackTint)
                .frame(width: size, height: size)
                .background((dimmed ? Color.primary : fallbackTint).opacity(dimmed ? 0.05 : 0.15), in: shape)
                .accessibilityHidden(true)
        }
    }

    @ViewBuilder
    private func iconView(for spec: IconSpec) -> some View {
        let iconSize = size * spec.scale
        switch spec.style {
        case .tinted(let color):
            Image(spec.assetName)
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: iconSize, height: iconSize)
                .foregroundStyle(dimmed ? Color.daMutedText : color)
        case .monochrome:
            Image(spec.assetName)
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: iconSize, height: iconSize)
                .foregroundStyle(dimmed ? Color.daMutedText : Color.daPrimaryText)
        case .multicolor:
            Image(spec.assetName)
                .renderingMode(.original)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: iconSize, height: iconSize)
                .saturation(dimmed ? 0 : 1)
                .opacity(dimmed ? 0.45 : 1)
        }
    }

    private func tileBackground(for style: IconStyle) -> Color {
        if dimmed { return Color.primary.opacity(0.05) }
        switch style {
        case .tinted(let color):
            return color.opacity(0.14)
        case .monochrome:
            return Color.primary.opacity(0.08)
        case .multicolor(let tileTint):
            return tileTint.opacity(0.12)
        }
    }
}
