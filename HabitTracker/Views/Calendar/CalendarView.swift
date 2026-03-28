//
//  CalendarView.swift
//  HabitTracker
//
//  캘린더 뷰 - 월별 달성 현황
//

import SwiftUI
import SwiftData

/// 캘린더 뷰 - 월별 습관 달성 현황 표시
struct CalendarView: View {
    @Query(sort: \Habit.sortOrder) private var habits: [Habit]

    /// 표시할 월 기준 날짜
    @State private var currentMonth: Date = Date()

    /// 요일 헤더
    private let weekdaySymbols = ["월", "화", "수", "목", "금", "토", "일"]

    /// 그리드 칼럼 (7열)
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)

    var body: some View {
        VStack(spacing: 16) {
            // 월 네비게이션
            monthNavigator

            // 요일 헤더
            weekdayHeader

            // 날짜 그리드
            dateGrid
        }
        .padding()
        .background(AppColor.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    /// 월 네비게이션 (이전/다음 월 이동)
    private var monthNavigator: some View {
        HStack {
            Button {
                moveMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundStyle(AppColor.teal)
            }

            Spacer()

            Text(currentMonth.formatted(as: "yyyy년 M월"))
                .font(.headline)
                .foregroundStyle(AppColor.textPrimary)

            Spacer()

            Button {
                moveMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .foregroundStyle(AppColor.teal)
            }
        }
    }

    /// 요일 헤더
    private var weekdayHeader: some View {
        HStack {
            ForEach(weekdaySymbols, id: \.self) { day in
                Text(day)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(AppColor.textSecondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    /// 날짜 그리드
    private var dateGrid: some View {
        let days = currentMonth.daysInMonth
        let firstWeekday = adjustedWeekday(for: days.first ?? currentMonth)

        return LazyVGrid(columns: columns, spacing: 8) {
            // 앞쪽 빈 셀
            ForEach(0..<firstWeekday, id: \.self) { _ in
                Text("")
                    .frame(height: 36)
            }

            // 날짜 셀
            ForEach(days, id: \.self) { date in
                let rate = completionRate(for: date)
                dayCell(date: date, rate: rate)
            }
        }
    }

    /// 날짜 셀 뷰
    private func dayCell(date: Date, rate: Double) -> some View {
        let day = Calendar.current.component(.day, from: date)
        let isToday = date.isToday

        return Text("\(day)")
            .font(.caption)
            .fontWeight(isToday ? .bold : .regular)
            .foregroundStyle(isToday ? AppColor.background : AppColor.textPrimary)
            .frame(width: 36, height: 36)
            .background {
                if isToday {
                    Circle().fill(AppColor.teal)
                } else if rate > 0 {
                    Circle().fill(AppColor.teal.opacity(rate * 0.7 + 0.1))
                }
            }
    }

    /// 특정 날짜의 달성률
    private func completionRate(for date: Date) -> Double {
        guard !habits.isEmpty else { return 0 }
        let completed = habits.filter { $0.isCompleted(on: date) }.count
        return Double(completed) / Double(habits.count)
    }

    /// 월 이동
    private func moveMonth(by value: Int) {
        if let newMonth = Calendar.current.date(byAdding: .month, value: value, to: currentMonth) {
            currentMonth = newMonth
        }
    }

    /// 월요일 시작 기준 조정된 요일 인덱스 (0=월, 6=일)
    private func adjustedWeekday(for date: Date) -> Int {
        let weekday = Calendar.current.component(.weekday, from: date) // 1=일, 2=월, ... 7=토
        return (weekday + 5) % 7
    }
}
