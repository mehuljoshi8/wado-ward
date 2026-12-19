import SwiftUI

struct SignInView: View {
    @EnvironmentObject private var store: ClosetStore
    @State private var name = ""
    @State private var error: String?
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            SwatchStrip(height: 22)
            VStack(spacing: 20) {
                Spacer()
                Text("Wado Ward")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Color.primary)
                Text("Type your name to open your closet.")
                    
                    .foregroundStyle(Color.secondary)

                TextField("Your name", text: $name)
                    
                    .foregroundStyle(Color.primary)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .focused($focused)
                    .onSubmit(submit)
                    .padding(14)
                    .background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 10))
                    .padding(.horizontal)

                if let error {
                    Text(error).font(.footnote).foregroundStyle(Theme.red)
                }

                Button("Open closet", action: submit)
                    .buttonStyle(BlockButtonStyle())
                Spacer()
                Text("There is no password. Anyone holding this phone can type your name.")
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding()
        }
        .background(Theme.background.ignoresSafeArea())
        .onAppear { focused = true }
    }

    private func submit() {
        error = store.signIn(name)
    }
}
