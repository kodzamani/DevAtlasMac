import SwiftUI

/// A trailing side panel for reading and copying a full AI prompt.
struct PromptDetailPanel: View {
    let entry: AIPromptEntry
    let onClose: () -> Void

    @State private var showsSource = false

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            content
            Divider()
            footer
        }
        .background(Color.daOffWhite.opacity(0.7))
        .overlay(alignment: .leading) {
            Divider().ignoresSafeArea()
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Label(entry.category.title, systemImage: entry.category.icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(entry.category.tint)
                Text(entry.template.title)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.daPrimaryText)
                Text(entry.template.description)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 12)

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 26, height: 26)
                    .background(Color.primary.opacity(0.07), in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.cancelAction)
            .accessibilityLabel("aiprompts.close".localized)
        }
        .padding(20)
    }

    private var content: some View {
        ScrollView {
            Group {
                if showsSource {
                    Text(entry.template.prompt)
                        .font(.system(size: 12, design: .monospaced))
                        .lineSpacing(3)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 10)
                } else {
                    CustomMarkdownView(content: entry.template.prompt)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 16)
        }
        .scrollIndicators(.hidden)
        // Each prompt and mode starts at the top instead of inheriting the previous offset.
        .id("\(entry.id)-\(showsSource)")
    }

    private var footer: some View {
        HStack(spacing: 12) {
            Picker("", selection: $showsSource) {
                Text("aiprompts.preview".localized).tag(false)
                Text("aiprompts.source".localized).tag(true)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .fixedSize()

            Text("aiprompts.wordCount".localized(entry.wordCount))
                .font(.system(size: 11, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(.secondary)

            Spacer()

            PromptCopyButton(prompt: entry.template.prompt, style: .prominent)
                .keyboardShortcut(.return, modifiers: .command)
                // A new prompt must not inherit the previous one's "Copied" state.
                .id(entry.id)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }
}
