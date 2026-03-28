//
//  PremiumView.swift
//  HabitTracker
//
//  프리미엄 구독 안내/구매 뷰
//

import SwiftUI

/// 프리미엄 구독 안내 및 구매 시트
struct PremiumView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var premiumService: PremiumService

    /// 프리미엄 혜택 목록
    private let benefits: [(icon: String, title: String, description: String)] = [
        ("infinity", "무제한 습관", "원하는 만큼 습관을 추가하세요"),
        ("chart.bar.fill", "상세 통계", "주간/월간 상세 분석 리포트"),
        ("tag.fill", "커스텀 카테고리", "나만의 카테고리를 만들어보세요"),
        ("paintbrush.fill", "테마 커스터마이징", "앱 색상과 아이콘 변경")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        // 헤더
                        VStack(spacing: 12) {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [AppColor.coral, AppColor.teal],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )

                            Text("프리미엄")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundStyle(AppColor.textPrimary)

                            Text("습관의 힘을 극대화하세요")
                                .font(.subheadline)
                                .foregroundStyle(AppColor.textSecondary)
                        }
                        .padding(.top, 20)

                        // 혜택 목록
                        VStack(spacing: 16) {
                            ForEach(benefits, id: \.title) { benefit in
                                HStack(spacing: 16) {
                                    Image(systemName: benefit.icon)
                                        .font(.title2)
                                        .foregroundStyle(AppColor.teal)
                                        .frame(width: 40)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(benefit.title)
                                            .font(.headline)
                                            .foregroundStyle(AppColor.textPrimary)

                                        Text(benefit.description)
                                            .font(.caption)
                                            .foregroundStyle(AppColor.textSecondary)
                                    }

                                    Spacer()
                                }
                                .padding()
                                .background(AppColor.cardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }

                        // 가격 및 구매 버튼
                        VStack(spacing: 16) {
                            Text("\(AppConstants.premiumMonthlyPrice) / 월")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(AppColor.textPrimary)

                            Button {
                                Task {
                                    await premiumService.purchasePremium()
                                }
                            } label: {
                                Text(premiumService.isPurchasing ? "처리 중..." : "구독하기")
                                    .font(.headline)
                                    .foregroundStyle(AppColor.background)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(AppColor.teal)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .disabled(premiumService.isPurchasing)

                            Button {
                                Task {
                                    await premiumService.restorePurchases()
                                }
                            } label: {
                                Text("구매 복원")
                                    .font(.subheadline)
                                    .foregroundStyle(AppColor.textSecondary)
                            }

                            if let error = premiumService.errorMessage {
                                Text(error)
                                    .font(.caption)
                                    .foregroundStyle(AppColor.coral)
                            }
                        }
                    }
                    .padding()
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(AppColor.textSecondary)
                    }
                }
            }
        }
    }
}
