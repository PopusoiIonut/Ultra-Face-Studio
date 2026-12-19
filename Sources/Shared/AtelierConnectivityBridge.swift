import Foundation
import WatchConnectivity
import Combine

/// Synchronizes palette, numerals, GMT city, and monogram between Mihaela's paired iPhone and Apple Watch.
@MainActor
public final class AtelierConnectivityBridge: NSObject, ObservableObject {
    public static let shared = AtelierConnectivityBridge()
    
    @Published public var paletteRaw: String {
        didSet {
            UserDefaults.standard.set(paletteRaw, forKey: Keys.palette)
            pushStateToCounterpart()
        }
    }
    @Published public var numeralsRaw: String {
        didSet {
            UserDefaults.standard.set(numeralsRaw, forKey: Keys.numerals)
            pushStateToCounterpart()
        }
    }
    @Published public var gmtRaw: String {
        didSet {
            UserDefaults.standard.set(gmtRaw, forKey: Keys.gmt)
            pushStateToCounterpart()
        }
    }
    @Published public var monogram: String {
        didSet {
            UserDefaults.standard.set(monogram, forKey: Keys.monogram)
            pushStateToCounterpart()
        }
    }
    
    private enum Keys {
        static let palette = "atelier_palette"
        static let numerals = "atelier_numerals"
        static let gmt = "atelier_gmt_city"
        static let monogram = "atelier_monogram"
    }
    
    private var isApplyingRemoteUpdate = false
    
    private override init() {
        let defaults = UserDefaults.standard
        self.paletteRaw = defaults.string(forKey: Keys.palette) ?? AtelierPalette.hermitageTangerine.rawValue
        self.numeralsRaw = defaults.string(forKey: Keys.numerals) ?? AtelierNumeralStyle.heritageEven.rawValue
        self.gmtRaw = defaults.string(forKey: Keys.gmt) ?? AtelierGMTCity.bucharest.rawValue
        self.monogram = defaults.string(forKey: Keys.monogram) ?? "MIHAELA"
        super.init()
        activateSessionIfSupported()
    }
    
    private func activateSessionIfSupported() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }
    
    private func pushStateToCounterpart() {
        guard !isApplyingRemoteUpdate, WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        
        let payload: [String: Any] = [
            Keys.palette: paletteRaw,
            Keys.numerals: numeralsRaw,
            Keys.gmt: gmtRaw,
            Keys.monogram: monogram
        ]
        try? session.updateApplicationContext(payload)
    }
    
    private nonisolated func applyReceivedContext(_ context: [String: Any]) {
        let p = context[Keys.palette] as? String
        let n = context[Keys.numerals] as? String
        let g = context[Keys.gmt] as? String
        let m = context[Keys.monogram] as? String
        
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            self.isApplyingRemoteUpdate = true
            if let p = p { self.paletteRaw = p }
            if let n = n { self.numeralsRaw = n }
            if let g = g { self.gmtRaw = g }
            if let m = m { self.monogram = m }
            self.isApplyingRemoteUpdate = false
        }
    }
}

extension AtelierConnectivityBridge: WCSessionDelegate {
    public nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        if activationState == .activated && !session.receivedApplicationContext.isEmpty {
            applyReceivedContext(session.receivedApplicationContext)
        }
    }
    
    public nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        applyReceivedContext(applicationContext)
    }
    
    #if os(iOS)
    public nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}
    public nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
    #endif
}
