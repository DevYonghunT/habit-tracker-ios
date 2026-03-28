// PremiumStatusTests.swift
// PremiumStatus, AppConstants 테스트 — 프리미엄 제한, 상수값 검증

import XCTest
@testable import HabitTracker

final class PremiumStatusTests: XCTestCase {

    // MARK: - νₑ 정상 경로 — PremiumStatus

    func test_canAddHabit_freeUserUnderLimit_returnsTrue() {
        let status = PremiumStatus(isActive: false)

        XCTAssertTrue(status.canAddHabit(currentCount: 0))
        XCTAssertTrue(status.canAddHabit(currentCount: 1))
        XCTAssertTrue(status.canAddHabit(currentCount: 2))
    }

    func test_canAddHabit_freeUserAtLimit_returnsFalse() {
        let status = PremiumStatus(isActive: false)

        XCTAssertFalse(status.canAddHabit(currentCount: 3))
    }

    func test_canAddHabit_premiumUser_alwaysTrue() {
        let status = PremiumStatus(isActive: true)

        XCTAssertTrue(status.canAddHabit(currentCount: 0))
        XCTAssertTrue(status.canAddHabit(currentCount: 3))
        XCTAssertTrue(status.canAddHabit(currentCount: 100))
    }

    func test_canAccessDetailedStats_premiumTrue() {
        let status = PremiumStatus(isActive: true)
        XCTAssertTrue(status.canAccessDetailedStats)
    }

    func test_canAccessDetailedStats_freeFalse() {
        let status = PremiumStatus(isActive: false)
        XCTAssertFalse(status.canAccessDetailedStats)
    }

    func test_canUseCustomCategories_premiumTrue() {
        let status = PremiumStatus(isActive: true)
        XCTAssertTrue(status.canUseCustomCategories)
    }

    func test_canUseCustomCategories_freeFalse() {
        let status = PremiumStatus(isActive: false)
        XCTAssertFalse(status.canUseCustomCategories)
    }

    // MARK: - νμ 예외 경로

    func test_canAddHabit_freeUserOverLimit_returnsFalse() {
        let status = PremiumStatus(isActive: false)

        XCTAssertFalse(status.canAddHabit(currentCount: 5))
        XCTAssertFalse(status.canAddHabit(currentCount: 100))
    }

    // MARK: - ντ 경계 경로

    func test_canAddHabit_exactBoundary_freeUser() {
        let status = PremiumStatus(isActive: false)
        let limit = AppConstants.freeHabitLimit

        XCTAssertTrue(status.canAddHabit(currentCount: limit - 1))
        XCTAssertFalse(status.canAddHabit(currentCount: limit))
        XCTAssertFalse(status.canAddHabit(currentCount: limit + 1))
    }

    func test_premiumStatus_withExpirationDate_setsCorrectly() {
        let expDate = Date().adding(days: 30)
        let status = PremiumStatus(isActive: true, expirationDate: expDate)

        XCTAssertTrue(status.isActive)
        XCTAssertNotNil(status.expirationDate)
    }

    // MARK: - νₑ 정상 경로 — AppConstants

    func test_appConstants_freeHabitLimit_isThree() {
        XCTAssertEqual(AppConstants.freeHabitLimit, 3)
    }

    func test_appConstants_premiumPrice_notEmpty() {
        XCTAssertFalse(AppConstants.premiumMonthlyPrice.isEmpty)
    }

    func test_appConstants_premiumProductID_notEmpty() {
        XCTAssertFalse(AppConstants.premiumProductID.isEmpty)
    }

    func test_appConstants_appName_isHabitTracker() {
        XCTAssertEqual(AppConstants.appName, "HabitTracker")
    }

    // MARK: - StatsPeriod

    func test_statsPeriod_allCases_hasTwo() {
        XCTAssertEqual(StatsPeriod.allCases.count, 2)
    }

    func test_statsPeriod_rawValues_korean() {
        XCTAssertEqual(StatsPeriod.weekly.rawValue, "주간")
        XCTAssertEqual(StatsPeriod.monthly.rawValue, "월간")
    }
}
