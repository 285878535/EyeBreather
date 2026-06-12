import SwiftUI
import UniformTypeIdentifiers

/// 统计视图
struct StatisticsView: View {
    @ObservedObject private var statsManager = BreakStatisticsManager.shared

    /// 最近 7 天的统计（按日期倒序）
    private var weeklyStats: [DailyBreakStatistics] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -6, to: Date()) ?? Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let cutoffKey = formatter.string(from: cutoff)
        return statsManager.allStatistics
            .filter { $0.date >= cutoffKey }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        VStack(spacing: 20) {
            // 今日概览
            todayOverviewCard

            // 本周趋势
            weeklyTrendCard

            // 导出按钮
            HStack {
                Spacer()
                Button("导出 CSV") {
                    exportData()
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(20)
        .frame(width: 480, height: 420)
    }

    // MARK: - Today Overview

    private var todayOverviewCard: some View {
        GroupBox("📊 今日概览") {
            HStack(spacing: 30) {
                statItem(
                    title: "休息时长",
                    value: statsManager.todayStatistics.formattedBreakTime,
                    icon: "clock"
                )

                Divider()
                    .frame(height: 50)

                statItem(
                    title: "完成休息",
                    value: "\(statsManager.todayStatistics.completedBreaks) 次",
                    icon: "checkmark.circle"
                )

                Divider()
                    .frame(height: 50)

                statItem(
                    title: "跳过休息",
                    value: "\(statsManager.todayStatistics.skippedBreaks) 次",
                    icon: "xmark.circle"
                )

                Divider()
                    .frame(height: 50)

                statItem(
                    title: "完成率",
                    value: String(format: "%.0f%%", statsManager.todayStatistics.completionRate * 100),
                    icon: "chart.pie"
                )
            }
            .padding()
        }
    }

    private func statItem(title: String, value: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.accentColor)

            Text(value)
                .font(.title3.bold())

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    // MARK: - Weekly Trend

    private var weeklyTrendCard: some View {
        GroupBox("📈 本周趋势") {
            if weeklyStats.isEmpty {
                Text("暂无数据")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 150)
            } else {
                VStack(spacing: 0) {
                    // 表头
                    HStack {
                        Text("日期")
                            .frame(width: 100, alignment: .leading)
                        Text("休息时长")
                            .frame(width: 80)
                        Text("完成")
                            .frame(width: 50)
                        Text("跳过")
                            .frame(width: 50)
                        Text("完成率")
                            .frame(width: 70)
                    }
                    .font(.caption.bold())
                    .foregroundColor(.secondary)
                    .padding(.vertical, 8)

                    Divider()

                    // 数据行
                    ForEach(weeklyStats, id: \.date) { stats in
                        HStack {
                            Text(formatDateKey(stats.date))
                                .frame(width: 100, alignment: .leading)
                            Text(stats.formattedBreakTime)
                                .frame(width: 80)
                            Text("\(stats.completedBreaks)")
                                .frame(width: 50)
                            Text("\(stats.skippedBreaks)")
                                .frame(width: 50)
                            Text(String(format: "%.0f%%", stats.completionRate * 100))
                                .frame(width: 70)
                        }
                        .font(.caption)
                        .padding(.vertical, 6)

                        if stats.date != weeklyStats.last?.date {
                            Divider()
                        }
                    }
                }
                .padding()
            }
        }
    }

    private func formatDateKey(_ dateKey: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        guard let date = formatter.date(from: dateKey) else { return dateKey }

        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "MM-dd E"
        displayFormatter.locale = Locale(identifier: "zh_CN")

        return displayFormatter.string(from: date)
    }

    // MARK: - Export

    private func exportData() {
        var csv = "日期,休息时长(分钟),完成休息,跳过休息,完成率\n"
        for stats in weeklyStats {
            let minutes = stats.totalBreakSeconds / 60
            csv += "\(stats.date),\(minutes),\(stats.completedBreaks),\(stats.skippedBreaks),\(String(format: "%.1f", stats.completionRate * 100))%\n"
        }

        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [.commaSeparatedText]
        savePanel.nameFieldStringValue = "eyebreather-stats.csv"

        if savePanel.runModal() == .OK, let saveURL = savePanel.url {
            do {
                try csv.write(to: saveURL, atomically: true, encoding: .utf8)
            } catch {
                print("保存文件失败: \(error)")
            }
        }
    }
}

#Preview {
    StatisticsView()
}
