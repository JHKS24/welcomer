import SwiftUI
import UniformTypeIdentifiers
import WelcomerAppSupport

struct DropZoneView: View {
    @ObservedObject var state: WelcomerViewState

    var body: some View {
        VStack(spacing: 14) {
            Spacer(minLength: 10)

            VStack(spacing: 14) {
                Image(systemName: "arrow.down.doc")
                    .font(.system(size: 48, weight: .regular))
                    .foregroundStyle(state.isDropTargeted ? Color.accentColor : Color.secondary)

                Text(state.isDropTargeted ? state.copy.dragOverHeadline : state.copy.dropHeadline)
                    .font(.title2.weight(.semibold))
                    .multilineTextAlignment(.center)

                Text(state.copy.dropSubheadline)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .frame(maxWidth: 440)

                Button(state.copy.chooseFiles) {
                    state.chooseFiles()
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(30)
            .background(state.isDropTargeted ? Color.accentColor.opacity(0.08) : Color.clear)
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(
                        state.isDropTargeted ? Color.accentColor : Color(nsColor: .separatorColor),
                        style: StrokeStyle(lineWidth: state.isDropTargeted ? 2 : 1.5, dash: state.isDropTargeted ? [] : [7, 5])
                    )
            }
            .contentShape(Rectangle())
            .onDrop(of: [UTType.fileURL.identifier], isTargeted: $state.isDropTargeted) { providers in
                Task { @MainActor in
                    let urls = await FileDropLoading.loadFileURLs(from: providers)
                    state.addURLs(urls)
                }
                return true
            }

            VStack(spacing: 8) {
                LanguagePickerView(state: state)

                Text(state.copy.howItWorks)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .help(state.copy.howItWorksHelp)
            }

            Spacer(minLength: 10)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(state.copy.dropAccessibilityLabel)
        .accessibilityHint(state.copy.dropAccessibilityHint)
    }
}
