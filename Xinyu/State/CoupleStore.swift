import Foundation
import Combine

final class CoupleStore: ObservableObject {
    static let maleKey = "xinyu.maleName"
    static let femaleKey = "xinyu.femaleName"
    static let adultKey = "xinyu.adultUnlocked"

    @Published var maleName: String {
        didSet { UserDefaults.standard.set(maleName, forKey: Self.maleKey) }
    }

    @Published var femaleName: String {
        didSet { UserDefaults.standard.set(femaleName, forKey: Self.femaleKey) }
    }

    @Published var adultUnlocked: Bool {
        didSet { UserDefaults.standard.set(adultUnlocked, forKey: Self.adultKey) }
    }

    init() {
        let defaults = UserDefaults.standard
        maleName = defaults.string(forKey: Self.maleKey) ?? ""
        femaleName = defaults.string(forKey: Self.femaleKey) ?? ""
        adultUnlocked = defaults.bool(forKey: Self.adultKey)
        if DemoMode.isActive {
            maleName = "阿宇"
            femaleName = "小棠"
            adultUnlocked = true
        }
    }

    var trimmedMaleName: String {
        maleName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedFemaleName: String {
        femaleName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var hasNames: Bool {
        !trimmedMaleName.isEmpty && !trimmedFemaleName.isEmpty
    }

    var maleDisplayName: String {
        trimmedMaleName.isEmpty ? "男生" : trimmedMaleName
    }

    var femaleDisplayName: String {
        trimmedFemaleName.isEmpty ? "女生" : trimmedFemaleName
    }

    func saveNames(male: String, female: String) {
        let cleanMale = male.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanFemale = female.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanMale.isEmpty, !cleanFemale.isEmpty else { return }
        maleName = cleanMale
        femaleName = cleanFemale
    }

    func unlockAdult() {
        adultUnlocked = true
    }

    func lockAdult() {
        adultUnlocked = false
    }
}