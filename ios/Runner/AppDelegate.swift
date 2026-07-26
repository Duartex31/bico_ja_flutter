import Flutter
import UIKit
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Chave da API do Google Maps (Sprint V3 — Módulo de Localização) —
    // OBRIGATÓRIO substituir pela chave real do projeto no Google Cloud
    // Console (com a "Maps SDK for iOS" ativada) antes de rodar em um
    // dispositivo de verdade. Sem uma chave válida aqui, o mapa não
    // carrega no iOS (mesma limitação do Android — ver AndroidManifest.xml).
    GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY_HERE")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
