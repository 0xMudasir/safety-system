import Flutter
import MessageUI
import UIKit

/// iOS doesn't let an app send SMS itself, so this opens a pre-filled message
/// that the user taps to send (CLAUDE.md §7, DECISIONS A3.16). It answers
/// "sent", "cancelled" or "failed" once the user closes the message. The Dart
/// side is `PlatformSmsSender`, through `lib/core/platform/`.
final class SmsChannel: NSObject, MFMessageComposeViewControllerDelegate {
  private static let channel = "com.fyp.safetysystem/sms"
  private static let methodSend = "send"
  private static let argumentPhoneNumber = "phoneNumber"
  private static let argumentText = "text"
  private static let outcomeSent = "sent"
  private static let outcomeCancelled = "cancelled"
  private static let outcomeFailed = "failed"
  private static let errorMissingArgument = "missing_argument"
  private static let messageMissingArgument = "phoneNumber and text are required"

  /// The answer for the message on screen; one message at a time.
  private var pendingResult: FlutterResult?

  func register(with messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: Self.channel, binaryMessenger: messenger)
      .setMethodCallHandler { [weak self] call, result in
        self?.handle(call, result: result)
      }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == Self.methodSend else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard let arguments = call.arguments as? [String: Any],
      let phoneNumber = arguments[Self.argumentPhoneNumber] as? String,
      let text = arguments[Self.argumentText] as? String
    else {
      result(
        FlutterError(
          code: Self.errorMissingArgument, message: Self.messageMissingArgument, details: nil))
      return
    }
    guard pendingResult == nil, MFMessageComposeViewController.canSendText(),
      let presenter = Self.topViewController()
    else {
      result(Self.outcomeFailed)
      return
    }
    let composer = MFMessageComposeViewController()
    composer.recipients = [phoneNumber]
    composer.body = text
    composer.messageComposeDelegate = self
    pendingResult = result
    presenter.present(composer, animated: true)
  }

  func messageComposeViewController(
    _ controller: MFMessageComposeViewController,
    didFinishWith result: MessageComposeResult
  ) {
    controller.dismiss(animated: true)
    let outcome: String
    switch result {
    case .sent: outcome = Self.outcomeSent
    case .cancelled: outcome = Self.outcomeCancelled
    default: outcome = Self.outcomeFailed
    }
    pendingResult?(outcome)
    pendingResult = nil
  }

  /// The screen on top, which presents the message.
  private static func topViewController() -> UIViewController? {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap(\.windows)
      .first { $0.isKeyWindow }
    var top = window?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }
}
