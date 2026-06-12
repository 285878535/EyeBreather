import AppKit
import Combine
import CoreGraphics

/// 屏幕护眼管理器
///
/// 通过调节显示器 gamma 曲线（降低蓝/绿通道输出）实现类似 Night Shift / f.lux 的
/// 暖色护眼效果。支持手动开关、强度调节、按时间自动调度与渐变过渡。
///
/// 注意：本功能与系统 Night Shift 都通过 gamma 实现，二者会互相覆盖，建议只启用其一。
@MainActor
final class EyeProtectionManager: ObservableObject {
    static let shared = EyeProtectionManager()

    /// 渐变过渡时长（分钟）：窗口边缘用于强度淡入/淡出的时间
    private let rampMinutes: Double = 30

    /// 重新校准定时器间隔（秒）：周期性重应用，抵御系统调亮度等导致的 gamma 复位
    private let reassertInterval: TimeInterval = 30

    /// 当前是否处于激活（已修改 gamma）状态
    @Published private(set) var isActive: Bool = false

    private var cancellables = Set<AnyCancellable>()
    private var timer: Timer?
    private var gammaApplied = false

    private init() {
        observeSystemEvents()
        registerDisplayReconfiguration()
        startTimer()
        evaluate()
    }

    // MARK: - 状态评估

    /// 计算当前应使用的护眼强度（0 表示不激活）
    private func effectiveIntensity() -> Float {
        let s = SettingsManager.shared.settings
        guard s.enableEyeProtection else { return 0 }

        let target = Float(s.eyeProtectionIntensity)
        switch s.eyeProtectionMode {
        case .manual:
            return target
        case .auto:
            guard let factor = scheduleFactor(settings: s) else { return 0 }
            return target * (s.eyeProtectionGradual ? factor : 1)
        }
    }

    /// 是否已启用护眼但当前不在生效状态（例如自动模式下不在时段内的「待命」）
    var isStandby: Bool {
        SettingsManager.shared.settings.enableEyeProtection && !isActive
    }

    /// 调度系数：窗口外返回 nil；固定模式返回 1；渐变模式返回 0...1 的边缘过渡系数
    private func scheduleFactor(settings s: AppSettings) -> Float? {
        let now = Calendar.current.dateComponents([.hour, .minute], from: Date())
        let nowMinutes = (now.hour ?? 0) * 60 + (now.minute ?? 0)
        let startMinutes = s.eyeProtectionStartHour * 60
        let endMinutes = s.eyeProtectionEndHour * 60

        // 窗口长度（处理跨午夜）
        var length = endMinutes - startMinutes
        if length <= 0 { length += 24 * 60 }

        // 当前距窗口起点的偏移
        var offset = nowMinutes - startMinutes
        if offset < 0 { offset += 24 * 60 }

        guard offset < length else { return nil } // 不在窗口内

        if !s.eyeProtectionGradual { return 1 }

        // 渐变：靠近起点淡入、靠近终点淡出，短窗口时收敛 ramp 以免重叠
        let ramp = min(rampMinutes, Double(length) / 2)
        guard ramp > 0 else { return 1 }
        let fromStart = Double(offset) / ramp
        let toEnd = Double(length - offset) / ramp
        let factor = min(fromStart, toEnd, 1)
        return Float(max(0, factor))
    }

    // MARK: - 应用 / 恢复

    /// 重新评估并应用当前护眼状态
    func evaluate() {
        let intensity = effectiveIntensity()
        if intensity > 0.001 {
            applyWarmth(intensity: intensity)
            isActive = true
        } else if gammaApplied {
            restore()
            isActive = false
        }
    }

    /// 通过 gamma 公式给所有在线显示器加暖色调
    private func applyWarmth(intensity: Float) {
        let clamped = max(0, min(1, intensity))
        // 红色保留，绿色轻度衰减，蓝色强衰减 —— 形成暖色护眼效果
        let redMax: CGGammaValue = 1.0
        let greenMax: CGGammaValue = 1.0 - clamped * 0.22
        let blueMax: CGGammaValue = 1.0 - clamped * 0.55

        for display in onlineDisplays() {
            CGSetDisplayTransferByFormula(
                display,
                0, redMax, 1.0,
                0, greenMax, 1.0,
                0, blueMax, 1.0
            )
        }
        gammaApplied = true
    }

    /// 恢复显示器原始（ColorSync 校准）gamma
    func restore() {
        CGDisplayRestoreColorSyncSettings()
        gammaApplied = false
    }

    private func onlineDisplays() -> [CGDirectDisplayID] {
        var count: UInt32 = 0
        CGGetOnlineDisplayList(0, nil, &count)
        guard count > 0 else { return [] }
        var displays = [CGDirectDisplayID](repeating: 0, count: Int(count))
        CGGetOnlineDisplayList(count, &displays, &count)
        return Array(displays.prefix(Int(count)))
    }

    // MARK: - 事件监听

    private func observeSystemEvents() {
        // 设置变更：立即重新评估
        NotificationCenter.default.publisher(for: .settingsDidChange)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.evaluate() }
            .store(in: &cancellables)

        // 系统唤醒后 gamma 会被复位，需要重应用
        NSWorkspace.shared.notificationCenter.publisher(
            for: NSWorkspace.didWakeNotification
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] _ in self?.evaluate() }
        .store(in: &cancellables)
    }

    private func startTimer() {
        // 周期性重新评估：兼顾自动调度的时间推进与 gamma 复位后的重应用
        let t = Timer(timeInterval: reassertInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.evaluate() }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func registerDisplayReconfiguration() {
        // 显示器配置变化（分辨率切换、插拔等）会复位 gamma，需要重应用。
        // C 函数指针要求字面闭包且不捕获上下文。
        CGDisplayRegisterReconfigurationCallback({ _, flags, _ in
            guard flags.contains(.setModeFlag)
                || flags.contains(.addFlag)
                || flags.contains(.enabledFlag) else {
                return
            }
            Task { @MainActor in
                EyeProtectionManager.shared.evaluate()
            }
        }, nil)
    }
}
