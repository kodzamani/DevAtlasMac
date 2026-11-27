import SwiftUI

struct AIPromptsContentView: View {
    @Bindable var viewModel: AppViewModel

    @State private var selectedCategoryID: String?
    @State private var openedEntryID: String?

    private let entries = AIPromptLibrary.categories.flatMap { category in
        category.prompts.map { AIPromptEntry(template: $0, category: category) }
    }

    var body: some View {
        let matches = searchMatches
        let visible = matches.filter { selectedCategoryID == nil || $0.category.id == selectedCategoryID }
        let openedEntry = entries.first { $0.id == openedEntryID }

        // Keep this screen's ideal size from enlarging the split view and shifting its sidebar.
        GeometryReader { geometry in
            HStack(spacing: 0) {
                library(visible: visible)

                if let openedEntry {
                    PromptDetailPanel(entry: openedEntry) { openedEntryID = nil }
                        .frame(width: min(max(geometry.size.width * 0.52, 380), 600))
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .animation(.easeOut(duration: 0.2), value: openedEntry != nil)
    }

    private func library(visible: [AIPromptEntry]) -> some View {
        ScrollView {
            // A plain stack: the library is a few dozen rows, and building them lazily mid-scroll
            // (each with a context menu and copy button) made scrolling hitch.
            VStack(alignment: .leading, spacing: 2) {
                header
                    .padding(.horizontal, 12)
                    .padding(.bottom, 14)
                categoryBar
                    .padding(.horizontal, 6)
                    .padding(.bottom, 4)

                if visible.isEmpty {
                    emptyState
                } else {
                    ForEach(AIPromptLibrary.categories) { category in
                        let rows = visible.filter { $0.category.id == category.id }

                        if !rows.isEmpty {
                            sectionHeader(category, count: rows.count)

                            ForEach(rows) { entry in
                                PromptRow(entry: entry, isSelected: openedEntryID == entry.id) {
                                    openedEntryID = openedEntryID == entry.id ? nil : entry.id
                                }
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 28)
            .padding(.top, 22)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .frame(maxWidth: .infinity)
    }

    private var searchMatches: [AIPromptEntry] {
        let query = viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return entries }
        return entries.filter { entry in
            [entry.template.title, entry.template.description, entry.category.title, entry.template.prompt]
                .contains { $0.localizedCaseInsensitiveContains(query) }
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("aiprompts.title".localized)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(Color.daPrimaryText)
            Text("aiprompts.description".localized)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Categories

    private var categoryBar: some View {
        FlowLayout(spacing: 2) {
            PromptCategoryChip(title: "aiprompts.all".localized, isSelected: selectedCategoryID == nil) {
                selectedCategoryID = nil
            }

            ForEach(AIPromptLibrary.categories) { category in
                PromptCategoryChip(title: category.title, isSelected: selectedCategoryID == category.id) {
                    selectedCategoryID = selectedCategoryID == category.id ? nil : category.id
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func sectionHeader(_ category: AIPromptCategory, count: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .foregroundStyle(category.tint)
                    .accessibilityHidden(true)
                Text(category.title)
                    .foregroundStyle(Color.daSecondaryText)
                Text("\(count)")
                    .monospacedDigit()
                    .foregroundStyle(Color.daMutedText)
            }
            .font(.system(size: 11, weight: .semibold))
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
        }
        .padding(.horizontal, 12)
        .padding(.top, 10)
        .padding(.bottom, 4)
    }

    // MARK: Empty

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(.tertiary)
            Text("aiprompts.empty".localized)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
            Button("aiprompts.empty.reset".localized) {
                viewModel.searchText = ""
                selectedCategoryID = nil
            }
            .buttonStyle(ChatChipButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

private struct PromptCategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(isSelected ? Color.daPrimaryText : Color.daTertiaryText)
                .padding(.horizontal, 9)
                .frame(height: 24)
                .background(Capsule().fill(Color.primary.opacity(isSelected ? 0.1 : isHovered ? 0.05 : 0)))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    AIPromptsContentView(viewModel: AppViewModel())
        .frame(width: 900, height: 640)
}
