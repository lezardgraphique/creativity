import Flutter
import PhotosUI
import UIKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var editorPlatformHandler: EditorPlatformHandler?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    editorPlatformHandler = EditorPlatformHandler(
      messenger: engineBridge.applicationRegistrar.messenger()
    )
  }
}

final class EditorPlatformHandler: NSObject, PHPickerViewControllerDelegate {
  private let channel: FlutterMethodChannel
  private var pickResult: FlutterResult?

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(
      name: "fr.lezardgraphique.creativity/editor",
      binaryMessenger: messenger
    )
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result) ?? result(FlutterMethodNotImplemented)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "pickImage":
      pickImage(result: result)
    case "sharePng":
      sharePng(call: call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func pickImage(result: @escaping FlutterResult) {
    guard pickResult == nil else {
      result(FlutterError(
        code: "image_picker_busy",
        message: "Une sélection d’image est déjà en cours.",
        details: nil
      ))
      return
    }
    guard let controller = topViewController() else {
      result(FlutterError(
        code: "image_picker_error",
        message: "Impossible d’ouvrir le sélecteur d’images.",
        details: nil
      ))
      return
    }
    pickResult = result
    var configuration = PHPickerConfiguration(photoLibrary: .shared())
    configuration.filter = .images
    configuration.selectionLimit = 1
    let picker = PHPickerViewController(configuration: configuration)
    picker.delegate = self
    controller.present(picker, animated: true)
  }

  func pickerDidCancel(_ picker: PHPickerViewController) {
    picker.dismiss(animated: true)
    finishPick(nil)
  }

  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    picker.dismiss(animated: true)
    guard let provider = results.first?.itemProvider else {
      finishPick(nil)
      return
    }
    provider.loadDataRepresentation(forTypeIdentifier: UTType.image.identifier) { [weak self] data, error in
      DispatchQueue.main.async {
        if let data {
          guard data.count <= 20 * 1024 * 1024 else {
            self?.finishPick(FlutterError(
              code: "image_picker_error",
              message: "Image trop lourde (20 Mo maximum).",
              details: nil
            ))
            return
          }
          self?.finishPick(FlutterStandardTypedData(data))
        } else {
          self?.finishPick(FlutterError(
            code: "image_picker_error",
            message: error?.localizedDescription ?? "Impossible de lire cette image.",
            details: nil
          ))
        }
      }
    }
  }

  private func finishPick(_ value: Any?) {
    let result = pickResult
    pickResult = nil
    result?(value)
  }

  private func sharePng(call: FlutterMethodCall, result: FlutterResult) {
    do {
      guard let arguments = call.arguments as? [String: Any],
            let typedData = arguments["bytes"] as? FlutterStandardTypedData,
            !typedData.data.isEmpty else {
        throw EditorPlatformError.invalidPng
      }
      let url = FileManager.default.temporaryDirectory
        .appendingPathComponent("creativity-\(UUID().uuidString).png")
      try typedData.data.write(to: url)
      let activity = UIActivityViewController(
        activityItems: [url],
        applicationActivities: nil
      )
      activity.completionWithItemsHandler = { _, _, _, _ in
        try? FileManager.default.removeItem(at: url)
      }
      guard let controller = topViewController() else {
        throw EditorPlatformError.missingViewController
      }
      if let popover = activity.popoverPresentationController {
        popover.sourceView = controller.view
        popover.sourceRect = CGRect(
          x: controller.view.bounds.midX,
          y: controller.view.bounds.midY,
          width: 1,
          height: 1
        )
        popover.permittedArrowDirections = []
      }
      controller.present(activity, animated: true)
      result(nil)
    } catch {
      result(FlutterError(
        code: "export_error",
        message: error.localizedDescription,
        details: nil
      ))
    }
  }

  private func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let window = scenes.flatMap { $0.windows }.first { $0.isKeyWindow }
      ?? scenes.first?.windows.first
    var controller = window?.rootViewController
    while let presented = controller?.presentedViewController {
      controller = presented
    }
    return controller
  }
}

enum EditorPlatformError: LocalizedError {
  case invalidPng
  case missingViewController

  var errorDescription: String? {
    switch self {
    case .invalidPng:
      return "Le PNG est vide."
    case .missingViewController:
      return "Impossible d’ouvrir la feuille de partage."
    }
  }
}
