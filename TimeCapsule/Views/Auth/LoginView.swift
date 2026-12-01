import SwiftUI

/// Production authentication screen with email/password sign-in, password visibility toggle, password reset, registration, and About sheet.
public struct LoginView: View {
    @ObservedObject var viewModel: AuthViewModel
    @State private var isShowingRegister: Bool = false
    @State private var isShowingAbout: Bool = false
    @State private var isPasswordVisible: Bool = false
    @FocusState private var focusedField: Field?
    
    private enum Field {
        case email, password
    }
    
    public init(viewModel: AuthViewModel) {
        self.viewModel = viewModel
    }
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    Spacer().frame(height: 20)
                    
                    // Brand Icon & Hero Title
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Theme.Colors.terracotta.opacity(0.12))
                                .frame(width: 88, height: 88)
                            
                            Image(systemName: "hourglass.bottomhalf.filled")
                                .font(.system(size: 38, weight: .semibold))
                                .foregroundColor(Theme.Colors.terracotta)
                        }
                        
                        Text("TimeCapsule")
                            .font(Theme.Typography.serifLargeTitle)
                            .foregroundColor(.primary)
                        
                        Text("Lock your thoughts today.\nUnlock your memories tomorrow.")
                            .font(Theme.Typography.serifQuote)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                    }
                    
                    // Form Fields
                    VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Email Address")
                                .font(Theme.Typography.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)
                            
                            TextField("you@example.com", text: $viewModel.email)
                                .font(Theme.Typography.subheadline)
                                .keyboardType(.emailAddress)
                                .textContentType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                                .focused($focusedField, equals: .email)
                                .padding(14)
                                .cardSurface(cornerRadius: 12)
                        }
                        
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Password")
                                .font(Theme.Typography.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)
                            
                            HStack(spacing: 8) {
                                Group {
                                    if isPasswordVisible {
                                        TextField("At least 6 characters", text: $viewModel.password)
                                    } else {
                                        SecureField("At least 6 characters", text: $viewModel.password)
                                    }
                                }
                                .font(Theme.Typography.subheadline)
                                .textContentType(.password)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                                .focused($focusedField, equals: .password)
                                
                                Button {
                                    isPasswordVisible.toggle()
                                } label: {
                                    Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                                        .font(.system(size: 15))
                                        .foregroundColor(.secondary)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(isPasswordVisible ? "Hide password" : "Show password")
                            }
                            .padding(14)
                            .cardSurface(cornerRadius: 12)
                        }
                        
                        HStack {
                            Spacer()
                            Button("Forgot Password?") {
                                focusedField = nil
                                Task {
                                    await viewModel.sendPasswordReset()
                                }
                            }
                            .font(Theme.Typography.caption)
                            .fontWeight(.medium)
                            .foregroundColor(Theme.Colors.terracotta)
                            .disabled(viewModel.isLoading)
                        }
                        
                        if let error = viewModel.errorMessage {
                            Text(error)
                                .font(Theme.Typography.caption)
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                                .padding(.top, 4)
                        }
                        
                        if let info = viewModel.infoMessage {
                            Text(info)
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.Colors.emerald)
                                .multilineTextAlignment(.center)
                                .padding(.top, 4)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Actions
                    VStack(spacing: 12) {
                        Button {
                            focusedField = nil
                            Task {
                                await viewModel.signIn()
                            }
                        } label: {
                            HStack {
                                if viewModel.isLoading {
                                    ProgressView().tint(.white)
                                } else {
                                    Text("Sign In")
                                }
                            }
                        }
                        .tactilePrimary(cornerRadius: 14)
                        .disabled(viewModel.isLoading)
                        
                        Button {
                            focusedField = nil
                            viewModel.prepareForRegistration()
                            isShowingRegister = true
                        } label: {
                            Text("Create an Account")
                        }
                        .tactileSecondary(cornerRadius: 14)
                        
                        Button {
                            HapticFeedback.shared.light()
                            isShowingAbout = true
                        } label: {
                            Label("About TimeCapsule", systemImage: "info.circle")
                                .font(Theme.Typography.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 10)
                    }
                    .padding(.horizontal, 24)
                }
                .padding(.bottom, 40)
            }
            .background(Theme.Colors.adaptiveBackground.ignoresSafeArea())
            .sheet(isPresented: $isShowingRegister) {
                RegisterView(viewModel: viewModel)
            }
            .sheet(isPresented: $isShowingAbout) {
                AboutView()
            }
        }
    }
}
