import SwiftUI
import WelcomerCore

struct ContentView: View {
    @StateObject var state: WelcomerViewState

    var body: some View {
        VStack(spacing: 0) {
            switch state.screenState {
            case .empty:
                DropZoneView(state: state)
                    .padding(28)
            case .review(let candidates):
                ReviewView(state: state, candidates: candidates)
            case .result(let log):
                ResultView(state: state, log: log)
                    .padding(28)
            }
        }
        .background(.regularMaterial)
        .alert(state.copy.alertTitle, isPresented: alertBinding) {
            Button(state.copy.ok, role: .cancel) {}
        } message: {
            Text(state.alertMessage ?? "")
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { state.alertMessage != nil },
            set: { isPresented in
                if !isPresented {
                    state.alertMessage = nil
                }
            }
        )
    }
}

struct LanguagePickerView: View {
    @ObservedObject var state: WelcomerViewState

    var body: some View {
        Picker(state.copy.languagePickerLabel, selection: $state.language) {
            ForEach(AppLanguage.allCases) { language in
                Text(language.displayName(in: state.language)).tag(language)
            }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .frame(width: 230)
        .accessibilityLabel(state.copy.languagePickerLabel)
    }
}
