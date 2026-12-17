import EventKit
import EventKitUI
import Flutter
import UIKit

/// Opens the system's "new event" screen filled in from Dart
/// (lib/services/device_calendar.dart). The person saves or cancels there; the
/// app never reads the calendar. From iOS 17 that screen needs no permission;
/// before, the system asks for access first.
final class CalendarChannel: NSObject, EKEventEditViewDelegate {
  private let channel: FlutterMethodChannel
  private let store = EKEventStore()

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "tools.prayer.app/calendar", binaryMessenger: messenger)
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "newEvent", let args = call.arguments as? [String: Any] else {
        result(FlutterMethodNotImplemented)
        return
      }
      self?.newEvent(args, result: result)
    }
  }

  private func newEvent(_ args: [String: Any], result: @escaping FlutterResult) {
    if #available(iOS 17.0, *) {
      show(args, result: result)
      return
    }
    store.requestAccess(to: .event) { granted, _ in
      DispatchQueue.main.async {
        granted ? self.show(args, result: result) : result(false)
      }
    }
  }

  private func show(_ args: [String: Any], result: FlutterResult) {
    guard let start = args["start"] as? NSNumber, let end = args["end"] as? NSNumber,
      let presenter = Self.topViewController()
    else {
      result(false)
      return
    }
    let event = EKEvent(eventStore: store)
    event.title = args["title"] as? String
    event.notes = args["notes"] as? String
    event.startDate = Date(timeIntervalSince1970: start.doubleValue / 1000)
    event.endDate = Date(timeIntervalSince1970: end.doubleValue / 1000)
    event.timeZone = (args["timezone"] as? String).flatMap { TimeZone(identifier: $0) }
    if let rule = (args["rule"] as? String).flatMap(Self.recurrence) {
      event.addRecurrenceRule(rule)
    }
    let editor = EKEventEditViewController()
    editor.eventStore = store
    editor.event = event
    editor.editViewDelegate = self
    presenter.present(editor, animated: true)
    result(true)
  }

  func eventEditViewController(
    _ controller: EKEventEditViewController, didCompleteWith action: EKEventEditViewAction
  ) {
    controller.dismiss(animated: true)
  }

  /// The few rules a prayer time repeats by: daily, weekly on days, monthly on
  /// a day of the month or on the first of a weekday, each until a moment.
  private static func recurrence(_ rule: String) -> EKRecurrenceRule? {
    var parts: [String: String] = [:]
    for part in rule.split(separator: ";") {
      let pair = part.split(separator: "=", maxSplits: 1)
      if pair.count == 2 { parts[String(pair[0])] = String(pair[1]) }
    }
    let frequencies: [String: EKRecurrenceFrequency] = [
      "DAILY": .daily, "WEEKLY": .weekly, "MONTHLY": .monthly,
    ]
    guard let frequency = frequencies[parts["FREQ"] ?? ""] else { return nil }
    let weekdays: [String: EKWeekday] = [
      "SU": .sunday, "MO": .monday, "TU": .tuesday, "WE": .wednesday,
      "TH": .thursday, "FR": .friday, "SA": .saturday,
    ]
    let days = parts["BYDAY"]?.split(separator: ",").compactMap { day -> EKRecurrenceDayOfWeek? in
      guard let weekday = weekdays[String(day.suffix(2))] else { return nil }
      return day.count > 2
        ? EKRecurrenceDayOfWeek(weekday, weekNumber: Int(day.dropLast(2)) ?? 1)
        : EKRecurrenceDayOfWeek(weekday)
    }
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(identifier: "UTC")
    formatter.dateFormat = "yyyyMMdd'T'HHmmss'Z'"
    let until = parts["UNTIL"].flatMap { formatter.date(from: $0) }
    return EKRecurrenceRule(
      recurrenceWith: frequency,
      interval: 1,
      daysOfTheWeek: days,
      daysOfTheMonth: parts["BYMONTHDAY"].flatMap { Int($0) }.map { [NSNumber(value: $0)] },
      monthsOfTheYear: nil,
      weeksOfTheYear: nil,
      daysOfTheYear: nil,
      setPositions: nil,
      end: until.map { EKRecurrenceEnd(end: $0) })
  }

  private static func topViewController() -> UIViewController? {
    let scene = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .first { $0.activationState == .foregroundActive }
    var top = scene?.windows.first { $0.isKeyWindow }?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top
  }
}
