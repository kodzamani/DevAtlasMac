import SwiftUI
import AppKit

/// A library prompt together with the category it belongs to.
struct AIPromptEntry: Identifiable {
    let template: AIPromptTemplate
    let category: AIPromptCategory

    var id: String { template.id }
    var wordCount: Int { template.prompt.split(whereSeparator: \.isWhitespace).count }
}

extension AIPromptCategory {
    var tint: Color {
        switch id {
        case "codeQuality": .blue
        case "performance": .orange
        case "architecture": .purple
        case "testing": .green
        case "documentation": .teal
        case "debugging": .red
        case "networking": .indigo
        case "accessibility": .cyan
        case "localization": .mint
        case "cicd": .pink
        case "dependencies": .brown
        case "codeGeneration": .yellow
        default: .daAccent
        }
    }
}

/// Copies a prompt and briefly confirms it.
struct PromptCopyButton: View {
    enum Style { case icon, prominent }

    let prompt: String
    let style: Style

    @State private var copyCount = 0
    @State private var isCopied = false
    @State private var isHovered = false

    var body: some View {
        Button(action: copy) {
            switch style {
            case .icon:
                Image(systemName: isCopied ? "checkmark" : "doc.on.doc")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(isCopied ? Color.daGreen : Color.daSecondaryText)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 28, height: 28)
                    .background(Color.primary.opacity(isHovered ? 0.11 : 0.05), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .contentShape(Rectangle())
            case .prominent:
                HStack(spacing: 7) {
                    Image(systemName: isCopied ? "checkmark" : "doc.on.doc")
                        .contentTransition(.symbolEffect(.replace))
                    Text(isCopied ? "aiprompts.copied".localized : "aiprompts.copy".localized)
                }
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .frame(height: 32)
                .background(Capsule().fill(isCopied ? Color.daGreen : Color.daAccent))
                .brightness(isHovered ? 0.05 : 0)
                .contentShape(Capsule())
            }
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .help("aiprompts.copy".localized)
        .accessibilityLabel(isCopied ? "aiprompts.copied".localized : "aiprompts.copy".localized)
        .task(id: copyCount) {
            guard copyCount > 0 else { return }
            try? await Task.sleep(for: .seconds(1.8))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.2)) { isCopied = false }
        }
    }

    private func copy() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(prompt, forType: .string)
        withAnimation(.easeInOut(duration: 0.2)) { isCopied = true }
        copyCount += 1
    }
}

/// A quiet library row: opens the prompt on click, with a copy shortcut while hovered or selected.
struct PromptRow: View {
    let entry: AIPromptEntry
    let isSelected: Bool
    let onSelect: () -> Void

    @State private var isHovered = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 8, style: .continuous)
        let showsCopy = isHovered || isSelected

        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 3) {
                Text(entry.template.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.daPrimaryText)
                    .lineLimit(1)
                Text(entry.template.description)
                    .font(.system(size: 11.5))
                    .foregroundStyle(Color.daTertiaryText)
                    .lineLimit(2)
            }
            .multilineTextAlignment(.leading)
            .padding(.leading, 12)
            // Leaves room for the copy button.
            .padding(.trailing, 48)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(shape.fill(isSelected ? Color.daAccent.opacity(0.14) : Color.primary.opacity(isHovered ? 0.05 : 0)))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .overlay(alignment: .trailing) {
            PromptCopyButton(prompt: entry.template.prompt, style: .icon)
                .padding(.trailing, 10)
                .opacity(showsCopy ? 1 : 0)
        }
        .onHover { isHovered = $0 }
        .contextMenu {
            Button("aiprompts.copy".localized) {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(entry.template.prompt, forType: .string)
            }
        }
    }
}
