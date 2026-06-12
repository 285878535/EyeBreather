// EyeBreather/Features/Timer/MenuBarView.swift
import SwiftUI

/// 菜单栏弹出视图 - 圆环式设计
struct MenuBarView: View {
    @ObservedObject private var timerManager = TimerManager.shared
    @ObservedObject private var appDetector = AppDetector.shared
    @ObservedObject private var statisticsManager = BreakStatisticsManager.shared
    @ObservedObject private var settingsManager = SettingsManager.shared
    @ObservedObject private var eyeProtection = EyeProtectionManager.shared

    var body: some View {
        VStack(spacing: 16) {
            // 圆环进度
            circularTimerView
            
            // 状态指示
            statusIndicatorView
            
            // 操作按钮
            actionButtonsView
            
            Divider()
                .padding(.horizontal)
            
            // 今日统计
            todayStatsView

            Divider()
                .padding(.horizontal)

            // 屏幕护眼快捷开关
            eyeProtectionToggleView

            Divider()
                .padding(.horizontal)

            // 底部工具栏
            toolbarView
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 12)
        .frame(width: 260)
        .background(.regularMaterial)
    }
    
    // MARK: - Circular Timer
    
    private var circularTimerView: some View {
        CircularProgressView(
            progress: timerProgress,
            timeText: timerText,
            subtitle: timerSubtitle,
            color: statusColor,
            size: 120
        )
        .padding(.top, 8)
    }
    
    private var timerProgress: Double {
        switch timerManager.state {
        case .breaking:
            return timerManager.breakProgress
        default:
            return timerManager.workProgress
        }
    }
    
    private var timerText: String {
        if appDetector.shouldPauseReminder {
            return "--:--"
        }
        
        switch timerManager.state {
        case .breaking:
            let remaining = timerManager.remainingBreakTime
            return String(format: "%d:%02d", remaining / 60, remaining % 60)
        default:
            let remaining = timerManager.remainingWorkTime
            return String(format: "%d:%02d", remaining / 60, remaining % 60)
        }
    }
    
    private var timerSubtitle: String {
        switch timerManager.state {
        case .breaking:
            return "休息中"
        case .idle:
            return "未启动"
        default:
            return "下次休息"
        }
    }
    
    // MARK: - Status Indicator
    
    private var statusIndicatorView: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
            
            Text(statusText)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    private var statusColor: Color {
        if appDetector.shouldPauseReminder {
            return .orange
        }
        switch timerManager.state {
        case .idle: return .gray
        case .working: return .green
        case .preBreak: return .yellow
        case .breaking: return .blue
        case .paused: return .orange
        }
    }
    
    private var statusText: String {
        if case .meeting = appDetector.pauseReason {
            return "会议中"
        }
        if case .focusApp(let name) = appDetector.pauseReason {
            return "专注模式 · \(name)"
        }
        switch timerManager.state {
        case .idle: return "未启动"
        case .working: return "工作中"
        case .preBreak: return "即将休息"
        case .breaking: return "休息中"
        case .paused: return "已暂停"
        }
    }
    
    // MARK: - Action Buttons
    
    private var actionButtonsView: some View {
        HStack(spacing: 12) {
            // 暂停/继续按钮
            Button(action: togglePause) {
                HStack(spacing: 4) {
                    Image(systemName: isPaused ? "play.fill" : "pause.fill")
                        .font(.caption)
                    Text(isPaused ? "继续" : "暂停")
                        .font(.subheadline)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            .buttonStyle(.bordered)
            .tint(.secondary)
            
            // 立即休息按钮
            Button(action: startBreakNow) {
                HStack(spacing: 4) {
                    Image(systemName: "eye.slash.fill")
                        .font(.caption)
                    Text("立即休息")
                        .font(.subheadline)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            .buttonStyle(.bordered)
            .tint(.accentColor)
            .disabled(timerManager.state == .breaking)
        }
        .padding(.horizontal, 4)
    }
    
    private var isPaused: Bool {
        timerManager.state == .paused || timerManager.state == .idle
    }
    
    private func togglePause() {
        switch timerManager.state {
        case .paused:
            timerManager.resume()
        case .idle:
            timerManager.start()
        case .working, .preBreak:
            timerManager.pause()
        default:
            break
        }
    }
    
    private func startBreakNow() {
        timerManager.startBreak()
        BreakWindowController.shared.showOverlay()
    }
    
    // MARK: - Today Stats
    
    private var todayStatsView: some View {
        VStack(spacing: 4) {
            HStack {
                Text("今日已休息")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(statisticsManager.todayStatistics.completedBreaks) 次")
                    .font(.caption)
                    .foregroundColor(.primary)
            }
            
            HStack {
                Text("已跳过")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(statisticsManager.todayStatistics.skippedBreaks) 次")
                    .font(.caption)
                    .foregroundColor(.primary)
            }
            
            if statisticsManager.todayStatistics.totalBreaks > 0 {
                HStack {
                    Text("完成率")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(String(format: "%.0f%%", statisticsManager.todayStatistics.completionRate * 100))
                        .font(.caption)
                        .foregroundColor(statisticsManager.todayStatistics.completionRate >= 0.8 ? .green : .orange)
                }
            }
        }
        .padding(.horizontal, 16)
    }
    
    // MARK: - Eye Protection Toggle

    /// 护眼状态文案：生效时显示强度百分比，启用但待命时显示「待命」，关闭时不显示
    private var eyeProtectionStatus: String? {
        if eyeProtection.isActive {
            return "\(Int(settingsManager.settings.eyeProtectionIntensity * 100))%"
        }
        if eyeProtection.isStandby {
            return "待命"
        }
        return nil
    }

    private var eyeProtectionToggleView: some View {
        VStack(spacing: 8) {
            Toggle(isOn: $settingsManager.settings.enableEyeProtection) {
                HStack(spacing: 6) {
                    Image(systemName: "sun.max")
                        .font(.caption)
                        .foregroundColor(eyeProtection.isActive ? .orange : .secondary)
                    Text("屏幕护眼")
                        .font(.subheadline)
                    if let status = eyeProtectionStatus {
                        Text(status)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .toggleStyle(.switch)
            .controlSize(.small)

            // 强度滑块（开启后显示，可直接手动调节）
            if settingsManager.settings.enableEyeProtection {
                HStack(spacing: 8) {
                    Image(systemName: "sun.min")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Slider(value: $settingsManager.settings.eyeProtectionIntensity, in: 0...1)
                        .controlSize(.mini)
                    Image(systemName: "moon.fill")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Toolbar

    private var toolbarView: some View {
        HStack(spacing: 0) {
            Button(action: openSettings) {
                Image(systemName: "gearshape")
                    .font(.title3)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundColor(.secondary)
            
            Button(action: openStatistics) {
                Image(systemName: "chart.bar")
                    .font(.title3)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundColor(.secondary)
            
            Button(action: quitApp) {
                Image(systemName: "xmark.circle")
                    .font(.title3)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
    
    private func openSettings() {
        SettingsWindowController.shared.showSettings()
    }
    
    private func openStatistics() {
        StatisticsWindowController.shared.showStatistics()
    }
    
    private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}

#Preview {
    MenuBarView()
}
