import Foundation
import UserNotifications

enum HabitReminderScheduler {
    static func requestAuthorizationIfNeeded() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    static func reschedule(habits: [HabitItem]) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let habitIDs = requests
                .map(\.identifier)
                .filter { $0.hasPrefix("habit-reminder-") }
            center.removePendingNotificationRequests(withIdentifiers: habitIDs)

            for habit in habits where habit.reminderEnabled {
                var comps = DateComponents()
                comps.hour = habit.reminderHour
                comps.minute = habit.reminderMinute

                let content = UNMutableNotificationContent()
                content.title = "Habit reminder"
                content.body = "Time for: \(habit.title)"
                content.sound = .default

                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
                let request = UNNotificationRequest(
                    identifier: "habit-reminder-\(habit.id.uuidString)",
                    content: content,
                    trigger: trigger
                )
                center.add(request, withCompletionHandler: nil)
            }
        }
    }

    static func cancelAll() {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let ids = requests.map(\.identifier).filter { $0.hasPrefix("habit-reminder-") }
            center.removePendingNotificationRequests(withIdentifiers: ids)
        }
    }
}
