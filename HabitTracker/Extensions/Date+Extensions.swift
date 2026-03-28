//
//  Date+Extensions.swift
//  HabitTracker
//
//  Date 유틸리티 확장
//

import Foundation

extension Date {
    /// 날짜의 시작 시점 (00:00:00)
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    /// 해당 주의 시작일 (월요일)
    var startOfWeek: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)
        return calendar.date(from: components) ?? self
    }

    /// 해당 월의 시작일
    var startOfMonth: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: components) ?? self
    }

    /// 해당 월의 마지막 일
    var endOfMonth: Date {
        let calendar = Calendar.current
        guard let range = calendar.range(of: .day, in: .month, for: self),
              let lastDay = range.last else { return self }
        var components = calendar.dateComponents([.year, .month], from: self)
        components.day = lastDay
        return calendar.date(from: components) ?? self
    }

    /// 해당 월의 모든 날짜 배열
    var daysInMonth: [Date] {
        let calendar = Calendar.current
        guard let range = calendar.range(of: .day, in: .month, for: self) else { return [] }
        return range.compactMap { day -> Date? in
            var components = calendar.dateComponents([.year, .month], from: self)
            components.day = day
            return calendar.date(from: components)
        }
    }

    /// 오늘인지 확인
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    /// 같은 날인지 비교
    func isSameDay(as other: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: other)
    }

    /// 포맷된 문자열 반환
    func formatted(as format: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: self)
    }

    /// n일 전/후 날짜
    func adding(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }
}
