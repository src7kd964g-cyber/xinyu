import Foundation
import SwiftUI

// MARK: - Task classification

enum TaskKind: String, CaseIterable, Codable, Identifiable {
    case truth
    case dare

    var id: String { rawValue }

    var title: String {
        switch self {
        case .truth: return "真心话"
        case .dare: return "大冒险"
        }
    }

    var icon: String {
        switch self {
        case .truth: return "bubble.left.and.bubble.right.fill"
        case .dare: return "flame.fill"
        }
    }

    var tint: Color {
        switch self {
        case .truth: return Palette.pink
        case .dare: return Palette.orange
        }
    }

    var secondaryTint: Color {
        switch self {
        case .truth: return Palette.violet
        case .dare: return Palette.rose
        }
    }
}

enum Difficulty: String, CaseIterable, Codable, Identifiable {
    case basic
    case medium
    case adult

    var id: String { rawValue }

    var title: String {
        switch self {
        case .basic: return "基础"
        case .medium: return "中等"
        case .adult: return "18+"
        }
    }

    var fullTitle: String {
        switch self {
        case .basic: return "基础 · 轻松破冰"
        case .medium: return "中等 · 心动升温"
        case .adult: return "18+ · 亲密限定"
        }
    }

    var summary: String {
        switch self {
        case .basic: return "轻松好玩，适合刚在一起或任何日常"
        case .medium: return "更靠近一点，聊聊感情与心里话"
        case .adult: return "暧昧亲密的成年情侣限定内容"
        }
    }

    var icon: String {
        switch self {
        case .basic: return "leaf.fill"
        case .medium: return "sparkles"
        case .adult: return "moon.stars.fill"
        }
    }

    var tint: Color {
        switch self {
        case .basic: return Palette.mint
        case .medium: return Palette.violet
        case .adult: return Palette.adult
        }
    }
}

struct GameTask: Identifiable, Hashable {
    let id: String
    let kind: TaskKind
    let difficulty: Difficulty
    let index: Int
    let text: String

    init(kind: TaskKind, difficulty: Difficulty, index: Int, text: String) {
        self.kind = kind
        self.difficulty = difficulty
        self.index = index
        self.text = text
        self.id = "\(kind.rawValue)-\(difficulty.rawValue)-\(index)"
    }
}

// MARK: - Players & routes

enum PlayerRole: Int, CaseIterable, Identifiable {
    case male
    case female

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .male: return "男生"
        case .female: return "女生"
        }
    }

    var tint: Color {
        switch self {
        case .male: return Palette.blue
        case .female: return Palette.pink
        }
    }

    var secondaryTint: Color {
        switch self {
        case .male: return Palette.cyan
        case .female: return Palette.rose
        }
    }

    var initialFallback: String {
        switch self {
        case .male: return "他"
        case .female: return "她"
        }
    }
}

enum GameRoute: String, Identifiable {
    case truthDare
    case board

    var id: String { rawValue }

    var title: String {
        switch self {
        case .truthDare: return "真心话大冒险"
        case .board: return "情侣飞行棋"
        }
    }

    var tint: Color {
        switch self {
        case .truthDare: return Palette.pink
        case .board: return Palette.blue
        }
    }

    var icon: String {
        switch self {
        case .truthDare: return "bubble.left.and.bubble.right.fill"
        case .board: return "square.grid.3x3.fill"
        }
    }
}

// MARK: - Board layout

enum BoardLayout {
    static let tileCount = 64

    /// The board is displayed as an 8 x 8 grid and follows a boustrophedon
    /// (snake) path: row 0 left-to-right, row 1 right-to-left, and so on.
    static func tileIndex(forGridIndex index: Int) -> Int {
        let row = index / 8
        let column = index % 8
        return row * 8 + (row % 2 == 0 ? column : 7 - column)
    }
}