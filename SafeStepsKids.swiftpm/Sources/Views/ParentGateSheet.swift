import SwiftUI

struct ParentGateSheet: View {
    let expectedPassword: String
    let onComplete: (Bool) -> Void

    @State private var passwordInput = ""
    @State private var infoText = "Enter the parent password to continue."

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text("Parent Check")
                    .font(.title2.weight(.bold))

                Text(infoText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                SecureField("Parent password", text: $passwordInput)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .accessibilityLabel("Parent password")

                Spacer()

                HStack {
                    Button("Cancel") {
                        onComplete(false)
                    }
                    Spacer()
                    Button("Unlock") {
                        verifyPassword()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(20)
            .navigationTitle("Parent")
        }
    }
    
    private func verifyPassword() {
        let expected = expectedPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        let entered = passwordInput.trimmingCharacters(in: .whitespacesAndNewlines)
        if !expected.isEmpty && entered == expected {
            onComplete(true)
        } else {
            infoText = "Password did not match. Try again."
            passwordInput = ""
        }
    }
}
