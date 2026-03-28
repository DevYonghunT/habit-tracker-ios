// DateExtensionsTests.swift
// Date+Extensions 테스트 — 날짜 유틸리티, 포맷팅, 계산

import XCTest
@testable import HabitTracker

final class DateExtensionsTests: XCTestCase {

    // MARK: - νₑ 정상 경로 (Happy Path)

    func test_startOfDay_removesTimeComponent() {
        let date = Date()
        let start = date.startOfDay

        let components = Calendar.current.dateComponents([.hour, .minute, .second], from: start)
        XCTAssertEqual(components.hour, 0)
        XCTAssertEqual(components.minute, 0)
        XCTAssertEqual(components.second, 0)
    }

    func test_isToday_currentDate_returnsTrue() {
        XCTAssertTrue(Date().isToday)
    }

    func test_isToday_yesterday_returnsFalse() {
        let yesterday = Date().adding(days: -1)
        XCTAssertFalse(yesterday.isToday)
    }

    func test_isSameDay_sameDayDifferentTime_returnsTrue() {
        let morning = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date())!
        let evening = Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: Date())!

        XCTAssertTrue(morning.isSameDay(as: evening))
    }

    func test_isSameDay_differentDays_returnsFalse() {
        let today = Date()
        let yesterday = today.adding(days: -1)

        XCTAssertFalse(today.isSameDay(as: yesterday))
    }

    func test_adding_positiveDays_movesForward() {
        let today = Date().startOfDay
        let threeDaysLater = today.adding(days: 3)

        let diff = Calendar.current.dateComponents([.day], from: today, to: threeDaysLater).day
        XCTAssertEqual(diff, 3)
    }

    func test_adding_negativeDays_movesBackward() {
        let today = Date().startOfDay
        let twoDaysAgo = today.adding(days: -2)

        let diff = Calendar.current.dateComponents([.day], from: twoDaysAgo, to: today).day
        XCTAssertEqual(diff, 2)
    }

    func test_startOfMonth_firstDayOfMonth() {
        let date = Date()
        let monthStart = date.startOfMonth

        let components = Calendar.current.dateComponents([.day], from: monthStart)
        XCTAssertEqual(components.day, 1)
    }

    func test_daysInMonth_returnsCorrectCount() {
        // 현재 월의 일수
        let days = Date().daysInMonth
        let expected = Calendar.current.range(of: .day, in: .month, for: Date())!.count

        XCTAssertEqual(days.count, expected)
    }

    func test_formatted_koreanLocale_returnsString() {
        let formatted = Date().formatted(as: "yyyy-MM-dd")

        XCTAssertFalse(formatted.isEmpty)
        XCTAssertTrue(formatted.contains("-"))
    }

    func test_formatted_dayOfWeek_returnsShortString() {
        let formatted = Date().formatted(as: "E")
        XCTAssertFalse(formatted.isEmpty)
    }

    // MARK: - νμ 예외 경로

    func test_adding_zeroDays_returnsSameDay() {
        let today = Date().startOfDay
        let same = today.adding(days: 0)

        XCTAssertTrue(today.isSameDay(as: same))
    }

    // MARK: - ντ 경계 경로

    func test_endOfMonth_lastDay_correct() {
        let date = Date()
        let endOfMonth = date.endOfMonth
        let nextDay = endOfMonth.adding(days: 1)

        // 다음 날은 다음 달이어야 함
        let endMonth = Calendar.current.component(.month, from: endOfMonth)
        let nextMonth = Calendar.current.component(.month, from: nextDay)
        XCTAssertNotEqual(endMonth, nextMonth)
    }

    func test_startOfDay_idempotent_sameResult() {
        let date = Date()
        let once = date.startOfDay
        let twice = once.startOfDay

        XCTAssertEqual(once, twice)
    }

    func test_adding_largeDays_works() {
        let today = Date().startOfDay
        let yearLater = today.adding(days: 365)

        let diff = Calendar.current.dateComponents([.day], from: today, to: yearLater).day
        XCTAssertEqual(diff, 365)
    }
}
