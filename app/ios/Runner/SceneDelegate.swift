import Flutter
import UIKit

/// ⚠️ **C'est ICI qu'arrive un fichier ouvert depuis l'extérieur, pas dans
/// l'`AppDelegate`.**
///
/// L'app adopte le cycle de vie par SCÈNES (`UIApplicationSceneManifest` +
/// `UISceneDelegateClassName` dans Info.plist — le gabarit iOS de Flutter le
/// pose depuis peu). Dès qu'une scène existe, UIKit livre les URL à
/// `scene(_:openURLContexts:)` et à `willConnectTo`, et n'appelle **jamais**
/// `application(_:open:options:)`. Un `AppDelegate` qui l'implémente a l'air
/// juste, compile, et ne se déclenche pas: « Ouvrir avec » lance l'app et ne
/// fait rien — exactement le symptôme observé.
///
/// Le tampon et le canal restent chez l'`AppDelegate` (voir `pendingOpen`): la
/// scène va et vient, lui pas, et c'est lui qui tient le canal du moteur.
class SceneDelegate: FlutterSceneDelegate {

  /// Démarrage à FROID causé par le fichier: l'URL arrive dans les options de
  /// connexion, pas par `openURLContexts`.
  override func scene(_ scene: UIScene,
                      willConnectTo session: UISceneSession,
                      options connectionOptions: UIScene.ConnectionOptions) {
    guard let windowScene = scene as? UIWindowScene,
          let app = UIApplication.shared.delegate as? AppDelegate else { return }
    // ONE engine draws in ONE window. The app declares multiple scenes (CarPlay
    // needs the manifest), so the system may connect a second window scene
    // while one is still connected — a new window on iPad, and on iPhone Duo,
    // whose inner display allows new windows too. A second FlutterViewController
    // on an engine that still has one leaves a black window. The scene that
    // connects last is the one being looked at: it takes the engine, and the
    // other window scenes are closed.
    for other in UIApplication.shared.connectedScenes where other !== scene {
      guard let otherScene = other as? UIWindowScene,
            other.session.role == .windowApplication else { continue }
      NSLog("[scene] closing window scene %@ — %@ takes the engine",
            other.session.persistentIdentifier, session.persistentIdentifier)
      for w in otherScene.windows where w.rootViewController is FlutterViewController {
        w.isHidden = true
        w.rootViewController = nil
      }
      UIApplication.shared.requestSceneSessionDestruction(
        other.session, options: nil, errorHandler: nil)
    }
    if app.playbackEngine.viewController != nil {
      app.playbackEngine.viewController = nil
    }
    NSLog("[scene] connect %@ size=%@ screen=%@ connected=%d",
          session.persistentIdentifier,
          NSCoder.string(for: windowScene.coordinateSpace.bounds.size),
          NSCoder.string(for: windowScene.screen.bounds.size),
          UIApplication.shared.connectedScenes.count)
    let window = UIWindow(windowScene: windowScene)
    window.rootViewController = FlutterViewController(
      engine: app.playbackEngine, nibName: nil, bundle: nil)
    self.window = window
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    window.makeKeyAndVisible()
    if let view = window.rootViewController?.view {
      HingeBridge.shared.attach(to: view, messenger: app.playbackEngine.binaryMessenger)
    }
    ingest(connectionOptions.urlContexts)
  }

  /// L'app tournait déjà.
  override func scene(_ scene: UIScene,
                      openURLContexts URLContexts: Set<UIOpenURLContext>) {
    // Les URL de FICHIER sont à nous; tout le reste (schémas des greffons,
    // retours OAuth) va à Flutter, qui les distribue.
    let files = URLContexts.filter { $0.url.isFileURL }
    let rest = URLContexts.subtracting(files)
    if !rest.isEmpty { super.scene(scene, openURLContexts: rest) }
    ingest(files)
  }

  private func ingest(_ contexts: Set<UIOpenURLContext>) {
    guard let app = UIApplication.shared.delegate as? AppDelegate else { return }
    for context in contexts where context.url.isFileURL {
      app.ingestOpenedFile(context.url)
    }
  }
}

/// Foldable iPhone: tells Dart when the hinge leaves « closed », so the phone's
/// portrait lock is lifted BEFORE the scene reaches the inner display
/// (orientation_lock.dart explains why the size alone comes too late).
///
/// Channel `rewamp/hinge`: `status` pushed on every change (UIHinge.Status raw
/// value: 0 unknown, 1 closed, 2 partially open, 3 fully open), and answered
/// on request — the first update can precede Dart's handler.
final class HingeBridge {
  static let shared = HingeBridge()
  private var channel: FlutterMethodChannel?
  private var status = 0

  func attach(to view: UIView, messenger: FlutterBinaryMessenger) {
    if channel == nil {
      let ch = FlutterMethodChannel(name: "rewamp/hinge", binaryMessenger: messenger)
      ch.setMethodCallHandler { [weak self] call, result in
        result(call.method == "status" ? (self?.status ?? 0) : FlutterMethodNotImplemented)
      }
      channel = ch
    }
    guard #available(iOS 27.1, *) else { return }
    view.addInteraction(UIHingeInteraction { [weak self] _, update in
      guard let self else { return }
      let now = update.hinge?.status.rawValue ?? 0
      guard now != self.status else { return }
      self.status = now
      NSLog("[hinge] status=%d", now)
      self.channel?.invokeMethod("status", arguments: now)
    })
  }
}
