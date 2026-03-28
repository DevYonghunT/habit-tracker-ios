//
//  StatisticsView.swift
//  HabitTracker
//
//  통계 탭 메인 뷰 - 주간/월간 차트
//

import SwiftUI
import SwiftData
import Charts

/// 통계 탭 - 주간/월간 달성률 차트
struct StatisticsView: View {
    @Query(sort: \Habit.sortOrder) private var habits: [Habit]
    @State private var viewModel = StatisticsViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // 기간 선택 세그먼트
                        periodPicker

                        // 달성률 차트
                        chartSection

                        // 요약 통계
                        summarySection

                        // 습관별 스트릭
                        streakSection
                    }
                    .padding()
                }
            }
            .navigationTitle("통계")
        }
    }

    /// 기간 선택 피커
    private var periodPicker: some View {
        Picker("기간", selection: $viewModel.selectedPeriod) {
            ForEach(StatsPeriod.allCases) { period in
                Text(period.rawValue).tag(period)
            }
        }
        .pickerStyle(.segmented)
    }

    /// 차트 섹션
    private var chartSection: some View {
        let data = viewModel.selectedPeriod == .weekly
            ? viewModel.weeklyData(for: habits)
            : viewModel.monthlyData(for: habits)

        return VStack(alignment: .leading, spacing: 12) {
            Text("달성률")
                .font(.headline)
                .foregroundStyle(AppColor.textPrimary)

            Chart(data) { point in
                BarMark(
                    x: .value("날짜", point.label),
                    y: .value("달성률", point.value * 100)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [AppColor.teal, AppColor.coral],
                        startPoint: .bottom,
                        endPoint: .top
                    )
                )
                .cornerRadius(4)
            }
            .chartYScale(domain: 0...100)
            .chartYAxis {
                AxisMarks(values: [0, 25, 50, 75, 100]) { value in
                    AxisValueLabel {
                        if let intValue = value.as(Int.self) {
                            Text("\(intValue)%")
                                .font(.caption2)
                                .foregroundStyle(AppColor.textSecondary)
                        }
                    }
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                        .foregroundStyle(AppColor.textSecondary.opacity(0.3))
                }
            }
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel()
                        .foregroundStyle(AppColor.textSecondary)
                }
            }
            .frame(height: 200)
            .padding()
            .background(AppColor.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    /// 요약 통계 섹션
    private var summarySection: some View {
        // 월간일 경우 실제 해당 월의 일수 사용
        let days: Int = {
            if viewModel.selectedPeriod == .weekly {
                return 7
            }
            let calendar = Calendar.current
            return calendar.range(of: .day, in: .month, for: Date())?.count ?? 30
        }()
        let avgRate = viewModel.averageCompletionRate(for: habits, days: days)

        return VStack(alignment: .leading, spacing: 12) {
            Text("요약")
                .font(.headline)
                .foregroundStyle(AppColor.textPrimary)

            HStack(spacing: 16) {
                StatCard(
                    title: "평균 달성률",
                    value: "\(Int(avgRate * 100))%",
                    icon: "chart.line.uptrend.xyaxis",
                    color: AppColor.teal
                )

                StatCard(
                    title: "총 습관 수",
                    value: "\(habits.count)",
                    icon: "list.bullet",
                    color: AppColor.coral
                )
            }
        }
    }

    /// 스트릭 섹션
    private var streakSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("스트릭")
                .font(.headline)
                .foregroundStyle(AppColor.textPrimary)

            ForEach(habits) { habit in
                HStack {
                    Image(systemName: habit.category.iconName)
                        .foregroundStyle(AppColor.categoryColor(for: habit.category))

                    Text(habit.name)
                        .foregroundStyle(AppColor.textPrimary)

                    Spacer()

                    VStack(alignment: .trailing) {
                        Label("\(habit.currentStreak)일 연속", systemImage: "flame.fill")
                            .font(.caption)
                            .foregroundStyle(AppColor.coral)

                        Label("최고 \(habit.bestStreak)일", systemImage: "trophy.fill")
                            .font(.caption2)
                            .foregroundStyle(AppColor.textSecondary)
                    }
                }
                .padding()
                .background(AppColor.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}

/// 요약 통계 카드 컴포넌트
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundStyle(AppColor.textPrimary)

            Text(title)
                .font(.caption)
                .foregroundStyle(AppColor.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(AppColor.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
