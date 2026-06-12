import SwiftUI
import AppKit

/// 设计系统常量
enum DesignConstants {
    // MARK: - Corner Radius
    enum CornerRadius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 14
    }

    // MARK: - Sidebar (使用系统颜色适配暗黑模式)
    enum Sidebar {
        static let width: CGFloat = 160
        // 使用系统颜色，自动适配暗黑模式
        static let backgroundColor = Color(nsColor: NSColor.windowBackgroundColor)
        static let selectedColor = Color(nsColor: NSColor.selectedContentBackgroundColor).opacity(0.3)
        static let hoverColor = Color(nsColor: NSColor.unemphasizedSelectedContentBackgroundColor).opacity(0.5)
    }
    
    // MARK: - Card
    enum Card {
        static let shadowOpacity: Double = 0.06
        static let shadowRadius: CGFloat = 8
        static let shadowY: CGFloat = 2
    }
    
    // MARK: - Settings Window
    enum SettingsWindow {
        static let width: CGFloat = 640
        static let height: CGFloat = 520
    }
}
