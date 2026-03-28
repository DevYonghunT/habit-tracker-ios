//
//  AddEditHabitView.swift
//  HabitTracker
//
//  습관 추가/편집 뷰
//

import SwiftUI
import SwiftData
import os

/// 습관 추가/편집 시트 뷰
struct AddEditHabitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var notificationService: NotificationService

    /// 편집 대상 습관 (nil이면 신규 추가)
    let habit: Habit?

    // 폼 상태
    @State private var name: String = ""
    @State private var selectedCategory: HabitCategory = .other
    @State private var reminderEnabled: Bool = false
    @State private var reminderTime: Date = {
        // 기본 리마인더 시간: 오전 9시
        var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        components.hour = 9
        components.minute = 0
        return Calendar.current.date(from: components) ?? Date()
    }()

    /// 편집 모드인지 확인
    private var isEditing: Bool { habit != nil }

    var body: some View {
        NavigationStack {
            Form {
                // 습관 이름 (최대 50자)
                Section("습관 이름") {
                    TextField("예: 물 8잔 마시기", text: $name)
                        .textInputAutocapitalization(.never)
                        .onChange(of: name) { _, newValue in
                            if newValue.count > 50 {
                                name = String(newValue.prefix(50))
                            }
                        }
                }

                // 카테고리 선택
                Section("카테고리") {
                    Picker("카테고리", selection: $selectedCategory) {
                        ForEach(HabitCategory.allCases) { category in
                            Label(category.rawValue, systemImage: category.iconName)
                                .tag(category)
                        }
                    }
                    .pickerStyle(.menu)
                }

                // 리마인더 설정
                Section("리마인더") {
                    Toggle("알림 받기", isOn: $reminderEnabled)
                        .tint(AppColor.teal)

                    if reminderEnabled {
                        DatePicker("알림 시간", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    }
                }
            }
            .navigationTitle(isEditing ? "습관 편집" : "새 습관")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        saveHabit()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                loadHabitData()
            }
        }
    }

    /// 편집 모드일 때 기존 데이터 로드
    private func loadHabitData() {
        guard let habit else { return }
        name = habit.name
        selectedCategory = habit.category
        reminderEnabled = habit.reminderEnabled
        if let time = habit.reminderTime {
            reminderTime = time
        }
    }

    /// 습관 저장
    private func saveHabit() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }

        if let habit {
            // 기존 습관 수정
            habit.name = trimmedName
            habit.category = selectedCategory
            habit.reminderEnabled = reminderEnabled
            habit.reminderTime = reminderEnabled ? reminderTime : nil

            updateReminder(for: habit)
        } else {
            // 새 습관 추가
            let newHabit = Habit(
                name: trimmedName,
                category: selectedCategory,
                reminderEnabled: reminderEnabled,
                reminderTime: reminderEnabled ? reminderTime : nil
            )
            modelContext.insert(newHabit)

            if reminderEnabled {
                updateReminder(for: newHabit)
            }
        }

        do {
            try modelContext.save()
        } catch {
            Logger(subsystem: "com.entangle.habittracker", category: "Habit").error("저장 실패: \(error.localizedDescription)")
        }

        dismiss()
    }

    /// 리마인더 업데이트
    private func updateReminder(for habit: Habit) {
        if habit.reminderEnabled, let time = habit.reminderTime {
            Task {
                let granted = await notificationService.requestAuthorization()
                if granted {
                    notificationService.scheduleReminder(for: habit.id, name: habit.name, at: time)
                }
            }
        } else {
            notificationService.removeReminder(for: habit.id)
        }
    }
}
