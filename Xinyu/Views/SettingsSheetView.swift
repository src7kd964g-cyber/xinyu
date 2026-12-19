import SwiftUI
import UIKit

struct SettingsSheetView: View {
    @EnvironmentObject private var store: CoupleStore
    @Environment(\.dismiss) private var dismiss

    @State private var maleName = ""
    @State private var femaleName = ""
    @State private var didLoad = false

    private var trimmedMale: String {
        maleName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedFemale: String {
        femaleName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSave: Bool {
        !trimmedMale.isEmpty && !trimmedFemale.isEmpty
    }

    var body: some View {
        ZStack {
            AuroraBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    nameSection
                    saveButton
                    adultSection
                    aboutSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 22)
                .padding(.bottom, 34)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            guard !didLoad else { return }
            didLoad = true
            maleName = store.maleName
            femaleName = store.femaleName
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("我们的小档案")
                    .font(Theme.rounded(26, .heavy))
                    .foregroundColor(.white)
                Text("昵称与内容偏好，只保存在这台手机上")
                    .font(Theme.rounded(12, .medium))
                    .foregroundColor(.white.opacity(0.52))
            }

            Spacer()

            Button("关闭") {
                dismiss()
            }
            .font(Theme.rounded(14, .bold))
            .foregroundColor(Palette.rose)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Capsule().fill(Color.white.opacity(0.08)))
            .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 0.8))
        }
    }

    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 11) {
            Text("情侣昵称")
                .font(Theme.rounded(12.5, .bold))
                .foregroundColor(.white.opacity(0.56))
                .padding(.leading, 4)

            nameField(role: .male, label: "男生昵称", placeholder: "比如：小宇", text: $maleName)
            nameField(role: .female, label: "女生昵称", placeholder: "比如：小棠", text: $femaleName)

            if !canSave {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.circle.fill")
                    Text("两个昵称都要填写才能保存。")
                }
                .font(Theme.rounded(11.5, .semibold))
                .foregroundColor(Palette.gold)
                .padding(.leading, 4)
            }
        }
    }

    private func nameField(role: PlayerRole, label: String, placeholder: String, text: Binding<String>) -> some View {
        let hasText = !text.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        return HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(role.tint.opacity(0.22))
                    .frame(width: 40, height: 40)
                Image(systemName: "person.fill")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(role.tint)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(Theme.rounded(11, .semibold))
                    .foregroundColor(.white.opacity(0.5))
                TextField(
                    "",
                    text: text,
                    prompt: Text(placeholder).foregroundColor(.white.opacity(0.28))
                )
                .font(Theme.rounded(17, .bold))
                .foregroundColor(.white)
                .tint(role.tint)
                .disableAutocorrection(true)
            }

            Spacer(minLength: 0)

            if hasText {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(role.tint)
            }
        }
        .padding(14)
        .glassCard(cornerRadius: 22, tint: role.tint, glow: false)
    }

    private var saveButton: some View {
        Button {
            store.saveNames(male: maleName, female: femaleName)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            dismiss()
        } label: {
            Label("保存昵称", systemImage: "checkmark")
        }
        .buttonStyle(PrimaryGlassButtonStyle(tint: Palette.pink, height: 54))
        .disabled(!canSave)
        .opacity(canSave ? 1.0 : 0.42)
    }

    private var adultSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Palette.adult.opacity(0.22))
                        .frame(width: 42, height: 42)
                    Image(systemName: "moon.stars.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Palette.adult)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("18+ 亲密限定")
                        .font(Theme.rounded(15.5, .bold))
                        .foregroundColor(.white)
                    Text(store.adultUnlocked ? "已开启 · 抽题与飞行棋均可选择" : "未开启 · 首次选择时需成年确认")
                        .font(Theme.rounded(11.5, .medium))
                        .foregroundColor(.white.opacity(0.54))
                        .lineLimit(2)
                }

                Spacer(minLength: 0)

                Text(store.adultUnlocked ? "已开启" : "未开启")
                    .font(Theme.rounded(11, .bold))
                    .foregroundColor(store.adultUnlocked ? Palette.adult : Color.white.opacity(0.55))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill((store.adultUnlocked ? Palette.adult : Color.white).opacity(0.14))
                    )
                    .overlay(
                        Capsule()
                            .stroke((store.adultUnlocked ? Palette.adult : Color.white).opacity(0.32), lineWidth: 0.8)
                    )
            }

            if store.adultUnlocked {
                Button {
                    store.lockAdult()
                    UISelectionFeedbackGenerator().selectionChanged()
                } label: {
                    Label("重新锁定 18+ 内容", systemImage: "lock.fill")
                }
                .buttonStyle(SecondaryGlassButtonStyle(tint: Palette.adult, height: 46, cornerRadius: 18))
            }

            Text("18+ 仅对成年情侣开放，内容为暧昧亲密向互动，不含露骨描写。任何一方不舒服，都可以随时暂停或跳过。")
                .font(Theme.rounded(11.5, .medium))
                .foregroundColor(.white.opacity(0.5))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .glassCard(cornerRadius: 26, tint: Palette.adult, glow: false)
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("关于题库")
                .font(Theme.rounded(12.5, .bold))
                .foregroundColor(.white.opacity(0.56))
                .padding(.leading, 4)

            VStack(spacing: 11) {
                infoRow("题库总量", "\(TaskBank.shared.totalCount) 条")
                Divider().background(Color.white.opacity(0.10))
                infoRow("真心话", "500 条 · 基础 200 / 中等 200 / 18+ 100")
                Divider().background(Color.white.opacity(0.10))
                infoRow("大冒险", "500 条 · 基础 200 / 中等 200 / 18+ 100")
                Divider().background(Color.white.opacity(0.10))
                infoRow("飞行棋任务", "64 格 × 3 档 = 192 个共享任务")
                Divider().background(Color.white.opacity(0.10))
                infoRow("版本", "心屿 1.0 · 第一版")
            }
            .padding(16)
            .glassCard(cornerRadius: 26, tint: Palette.violet, glow: false)
        }
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(title)
                .font(Theme.rounded(12, .semibold))
                .foregroundColor(.white.opacity(0.5))
            Spacer(minLength: 8)
            Text(value)
                .font(Theme.rounded(12, .bold))
                .foregroundColor(.white.opacity(0.86))
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}