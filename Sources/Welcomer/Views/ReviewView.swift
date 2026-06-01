import SwiftUI
import WelcomerCore

struct ReviewView: View {
    @ObservedObject var state: WelcomerViewState
    let candidates: [ReviewCandidate]

    var body: some View {
        VStack(spacing: 0) {
            header
            cautionBanner
            tableHeader
            Divider()
            List(candidates) { candidate in
                CandidateRow(state: state, candidate: candidate)
                    .listRowSeparator(.visible)
            }
            .listStyle(.inset)
            Divider()
            footer
        }
        .sheet(isPresented: $state.showingConfirm) {
            ConfirmUnblockSheet(state: state)
        }
    }

    private var header: some View {
        HStack {
            Text(state.copy.reviewTitle)
                .font(.title3.weight(.semibold))
            Spacer()
            Text(state.copy.selectedCounter(selected: state.selectedEligibleCount, total: candidates.count))
                .font(.callout)
                .foregroundStyle(.secondary)
            LanguagePickerView(state: state)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    private var cautionBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "info.circle")
            Text(state.copy.caution)
                .lineLimit(2)
            Spacer()
        }
        .font(.callout)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(.thinMaterial)
    }

    private var tableHeader: some View {
        HStack(spacing: 12) {
            Text("")
                .frame(width: 28)
            Text(state.copy.fileColumn)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(state.copy.originColumn)
                .frame(width: 150, alignment: .leading)
            Text(state.copy.statusColumn)
                .frame(width: 130, alignment: .leading)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(.secondary)
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }

    private var footer: some View {
        HStack {
            Button(state.copy.addMore) {
                state.chooseFiles()
            }
            .buttonStyle(.bordered)

            Spacer()

            Button(state.copy.cancel) {
                state.clear()
            }

            Button(state.copy.unblockSelected) {
                state.requestUnblockConfirmation()
            }
            .buttonStyle(.borderedProminent)
            .disabled(!state.primaryActionEnabled)
        }
        .padding(20)
    }
}

private struct CandidateRow: View {
    @ObservedObject var state: WelcomerViewState
    let candidate: ReviewCandidate

    var body: some View {
        HStack(spacing: 12) {
            Toggle("", isOn: selectionBinding)
                .labelsHidden()
                .disabled(!candidate.isEligible)
                .frame(width: 28)

            HStack(spacing: 10) {
                Image(nsImage: NSWorkspace.shared.icon(forFile: candidate.url.path))
                    .resizable()
                    .frame(width: 28, height: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(candidate.displayName)
                        .lineLimit(1)
                    Text(candidate.parentPath)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text(state.copy.originDisplay(for: candidate.metadata))
                .font(.callout)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .frame(width: 150, alignment: .leading)

            StatusPill(state: state, candidate: candidate)
                .frame(width: 130, alignment: .leading)
        }
        .opacity(candidate.isEligible ? 1 : 0.58)
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(state.copy.rowAccessibilityLabel(candidate: candidate, status: statusText))
    }

    private var selectionBinding: Binding<Bool> {
        Binding(
            get: { state.selectedCandidateIDs.contains(candidate.id) },
            set: { isSelected in
                if isSelected {
                    state.selectedCandidateIDs.insert(candidate.id)
                } else {
                    state.selectedCandidateIDs.remove(candidate.id)
                }
            }
        )
    }

    private var statusText: String {
        switch candidate.safetyDecision {
        case .allowed where candidate.metadata.hasQuarantine:
            state.copy.statusQuarantined
        case .allowed:
            state.copy.statusNoQuarantine
        case .refused(let failure):
            state.copy.safetyReason(failure)
        }
    }
}

private struct StatusPill: View {
    @ObservedObject var state: WelcomerViewState
    let candidate: ReviewCandidate

    var body: some View {
        Label(text, systemImage: symbol)
            .font(.caption.weight(.medium))
            .lineLimit(1)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(background, in: Capsule())
            .foregroundStyle(foreground)
            .help(text)
    }

    private var text: String {
        switch candidate.safetyDecision {
        case .allowed where candidate.metadata.hasQuarantine:
            state.copy.statusQuarantined
        case .allowed:
            state.copy.statusNoQuarantine
        case .refused:
            state.copy.statusCannotProcess
        }
    }

    private var symbol: String {
        switch candidate.safetyDecision {
        case .allowed where candidate.metadata.hasQuarantine:
            "lock.fill"
        case .allowed:
            "lock.open"
        case .refused:
            "exclamationmark.circle"
        }
    }

    private var background: Color {
        switch candidate.safetyDecision {
        case .allowed where candidate.metadata.hasQuarantine:
            Color.accentColor.opacity(0.14)
        case .allowed:
            Color.secondary.opacity(0.12)
        case .refused:
            Color.orange.opacity(0.16)
        }
    }

    private var foreground: Color {
        switch candidate.safetyDecision {
        case .allowed where candidate.metadata.hasQuarantine:
            .accentColor
        case .allowed:
            .secondary
        case .refused:
            .orange
        }
    }
}

private struct ConfirmUnblockSheet: View {
    @ObservedObject var state: WelcomerViewState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(state.copy.confirmTitle)
                .font(.title3.weight(.semibold))
            Text(state.copy.confirmBody)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                Spacer()
                Button(state.copy.cancel) {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)

                Button(state.copy.confirmUnblock) {
                    dismiss()
                    state.applySelected()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 420)
    }
}
