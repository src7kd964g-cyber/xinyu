import SwiftUI

struct CoupleSetupView: View {
    let route: GameRoute
    let onCancel: () -> Void
    let onConfirm: (String, String) -> Void

    @State private var maleName: String
    @State private var femaleName: String
    @FocusState private var focusedField: Field?

    enum Field: Hashable {
        case male
        case female
    }

    init(
        route: GameRoute,
        onCancel: @escaping () -> Void,
        onConfirm: @escaping (String, String) -> Void
    ) {
        self.route = route
        self.onCancel = onCancel
        self.onConfirm = onConfirm
        _maleName = State(initialValue: UserDefaults.standard.string(forKey: CoupleStore.maleKey) ?? "")
        _femaleName = State(initialValue: UserDefaults.standard.string(forKey: CoupleStore.femaleKey) ?? "")
    }

    private var trimmedMale: String {
        maleName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedFemale: String {
        femaleName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var missingFields: [String] {
        var missing: [String] = []
        if trimmedMale.isEmpty { missing.append("男生昵称") }
        if trimmedFemale.isEmpty { missing.append("女生昵称") }
        return missing
    }

    private var canProceed: Bool {
        missingFields.isEmpty
    }

    private var hintColor: Color {
        canProceed ? Palette.mint : Palette.gold
    }

    var body: some View {
        ZStack {
            AuroraBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    topBar

                    VStack(spacing: 8) {
                        Image("HeroHearts")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 134, height: 134)
                            .shadow(color: Palette.pink.opacity(0.25), radius: 18, x: 0, y: 10)

                        Text("先告诉我\n怎么称呼你们")
                            .font(Theme.rounded(31, .heavy))
                            .multilineTextAlignment(.center)
                            .lineSpacing(2)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.white, Color(hex: 0xFFD8E7), Color(hex: 0xCFC8FF)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        Text("男生和女生的昵称都要填写，\n才能进入\(route.title)。")
                            .font(Theme.rounded(14, .medium))
                            .foregroundColor(.white.opacity(0.58))
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .padding(.top, 2)
                    }

                    VStack(spacing: 10) {
                        nicknameField(
                            role: .male,
                            title: "男生昵称",
                            placeholder: "比如：小宇",
                            text: $maleName,
                            field: .male,
                            submitLabel: .next
                        ) {
                            focusedField = .female
                        }

                        HStack(spacing: 10) {
                            Rectangle()
                                .fill(Color.white.opacity(0.12))
                                .frame(height: 1)
                            ZStack {
                                Circle()
                                    .fill(Palette.rose.opacity(0.22))
                                    .frame(width: 32, height: 32)
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(Palette.rose)
                            }
                            Rectangle()
                                .fill(Color.white.opacity(0.12))
                                .frame(height: 1)
                        }

                        nicknameField(
                            role: .female,
                            title: "女生昵称",
                            placeholder: "比如：小棠",
                            text: $femaleName,
                            field: .female,
                            submitLabel: .done
                        ) {
                            focusedField = nil
                        }
                    }

                    validationHint

                    Button {
                        focusedField = nil
                        onConfirm(trimmedMale, trimmedFemale)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: route.icon)
                            Text("进入\(route.title)")
                            Image(systemName: "arrow.right")
                        }
                    }
                    .buttonStyle(PrimaryGlassButtonStyle(tint: route.tint, height: 58))
                    .disabled(!canProceed)
                    .opacity(canProceed ? 1.0 : 0.42)

                    Text("昵称只保存在本机，下次进入会自动带出，可随时修改。")
                        .font(Theme.rounded(11.5, .medium))
                        .foregroundColor(.white.opacity(0.42))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                }
                .padding(.horizontal, 20)
                .padding(.top, 6)
                .padding(.bottom, 30)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .preferredColorScheme(.dark)
    }

    private var topBar: some View {
        HStack {
            GlassIconButton(systemName: "chevron.left", size: 42) {
                onCancel()
            }

            Spacer()

            CapsuleTag(
                route == .truthDare ? "1000 道题卡已就绪" : "64 格 · 192 个任务已就绪",
                icon: route.icon,
                tint: route.tint
            )
        }
        .padding(.top, 2)
    }

    private func nicknameField(
        role: PlayerRole,
        title: String,
        placeholder: String,
        text: Binding<String>,
        field: Field,
        submitLabel: SubmitLabel,
        onSubmit: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                HStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(role.tint.opacity(0.24))
                            .frame(width: 28, height: 28)
                        Image(systemName: "person.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(role.tint)
                    }
                    Text(title)
                        .font(Theme.rounded(13, .bold))
                        .foregroundColor(.white.opacity(0.86))
                }

                Spacer()

                Text("必填")
                    .font(Theme.rounded(10, .bold))
                    .foregroundColor(role.tint)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(role.tint.opacity(0.14)))
            }

            TextField(
                "",
                text: text,
                prompt: Text(placeholder).foregroundColor(.white.opacity(0.28))
            )
            .font(Theme.rounded(21, .bold))
            .foregroundColor(.white)
            .tint(role.tint)
            .focused($focusedField, equals: field)
            .submitLabel(submitLabel)
            .onSubmit(onSubmit)
            .disableAutocorrection(true)
            .textInputAutocapitalization(.never)
        }
        .padding(16)
        .glassCard(cornerRadius: 24, tint: role.tint, glow: false)
    }

    private var validationHint: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: canProceed ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(hintColor)
                .padding(.top, 1)

            Text(
                canProceed
                    ? "两个昵称都填好了，可以出发。"
                    : "还需要填写：\(missingFields.joined(separator: "、"))。两个都要填才能开始。"
            )
            .font(Theme.rounded(12.5, .semibold))
            .foregroundColor(.white.opacity(0.74))
            .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(hintColor.opacity(0.12))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(hintColor.opacity(0.32), lineWidth: 0.8)
        )
    }
}