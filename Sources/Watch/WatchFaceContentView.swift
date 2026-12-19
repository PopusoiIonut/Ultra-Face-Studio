import SwiftUI
import WatchKit

struct WatchFaceContentView: View {
    @Environment(\.isLuminanceReduced) private var isLuminanceReduced
    @ObservedObject private var bridge = AtelierConnectivityBridge.shared
    
    @State private var crownSelectionIndex: Double = 0.0
    @State private var showCustomizeSheet: Bool = false
    @State private var showThemePill: Bool = false
    @State private var batteryLevel: Double = 0.90
    
    private var activePalette: AtelierPalette {
        AtelierPalette(rawValue: bridge.paletteRaw) ?? .hermitageTangerine
    }
    
    private var activeNumeralStyle: AtelierNumeralStyle {
        AtelierNumeralStyle(rawValue: bridge.numeralsRaw) ?? .heritageEven
    }
    
    private var activeGMTCity: AtelierGMTCity {
        AtelierGMTCity(rawValue: bridge.gmtRaw) ?? .bucharest
    }
    
    var body: some View {
        ZStack {
            // Smooth 60Hz sweeping hand when awake, low-power minute ticks in Always-On Display
            TimelineView(.animation(minimumInterval: isLuminanceReduced ? 1.0 : 1.0 / 60.0)) { context in
                AtelierDialView(
                    date: context.date,
                    palette: activePalette,
                    numeralStyle: activeNumeralStyle,
                    gmtCity: activeGMTCity,
                    monogram: bridge.monogram,
                    batteryLevel: batteryLevel,
                    isAlwaysOnDimmed: isLuminanceReduced
                )
            }
            .ignoresSafeArea()
            
            // Transient theme toast when rotating Digital Crown
            if showThemePill && !isLuminanceReduced {
                VStack {
                    Text(activePalette.shortTag)
                        .font(.system(size: 10, weight: .black, design: .monospaced))
                        .foregroundColor(.black)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(activePalette.primaryAccent))
                        .padding(.top, 6)
                    Spacer()
                }
                .transition(.opacity)
            }
        }
        .focusable(true)
        .digitalCrownRotation(
            $crownSelectionIndex,
            from: 0.0,
            through: Double(AtelierPalette.allCases.count - 1),
            by: 1.0,
            sensitivity: .low,
            isContinuous: true,
            isHapticFeedbackEnabled: true
        )
        .onChange(of: crownSelectionIndex) { _, newValue in
            let all = AtelierPalette.allCases
            let index = Int(newValue.rounded()) % all.count
            let safeIndex = index < 0 ? index + all.count : index
            let chosen = all[safeIndex]
            if chosen.rawValue != bridge.paletteRaw {
                bridge.paletteRaw = chosen.rawValue
                flashThemeToast()
            }
        }
        .onTapGesture(count: 2) {
            cyclePalette()
        }
        .onLongPressGesture(minimumDuration: 0.55) {
            WKInterfaceDevice.current().play(.click)
            showCustomizeSheet = true
        }
        .sheet(isPresented: $showCustomizeSheet) {
            WatchCustomizeSheet(
                selectedPaletteRaw: $bridge.paletteRaw,
                selectedNumeralsRaw: $bridge.numeralsRaw,
                selectedGMTRaw: $bridge.gmtRaw
            )
        }
        .onAppear {
            WKInterfaceDevice.current().isBatteryMonitoringEnabled = true
            refreshBattery()
            if let idx = AtelierPalette.allCases.firstIndex(of: activePalette) {
                crownSelectionIndex = Double(idx)
            }
        }
    }
    
    private func cyclePalette() {
        let all = AtelierPalette.allCases
        let currentIdx = all.firstIndex(of: activePalette) ?? 0
        let next = all[(currentIdx + 1) % all.count]
        bridge.paletteRaw = next.rawValue
        crownSelectionIndex = Double((currentIdx + 1) % all.count)
        WKInterfaceDevice.current().play(.click)
        flashThemeToast()
    }
    
    private func refreshBattery() {
        let raw = WKInterfaceDevice.current().batteryLevel
        if raw >= 0 {
            batteryLevel = Double(raw)
        }
    }
    
    private func flashThemeToast() {
        withAnimation(.easeInOut(duration: 0.2)) {
            showThemePill = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            withAnimation(.easeOut(duration: 0.3)) {
                showThemePill = false
            }
        }
    }
}

private struct WatchCustomizeSheet: View {
    @Binding var selectedPaletteRaw: String
    @Binding var selectedNumeralsRaw: String
    @Binding var selectedGMTRaw: String
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("ATELIER CUSTOMIZE")
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .foregroundColor(.orange)
                
                Text("Colorway")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.secondary)
                
                ForEach(AtelierPalette.allCases) { palette in
                    Button(action: {
                        selectedPaletteRaw = palette.rawValue
                        WKInterfaceDevice.current().play(.click)
                    }) {
                        HStack {
                            Circle()
                                .fill(palette.primaryAccent)
                                .frame(width: 10, height: 10)
                            Text(palette.rawValue)
                                .font(.system(size: 12, weight: .medium))
                            Spacer()
                            if selectedPaletteRaw == palette.rawValue {
                                Image(systemName: "checkmark")
                                    .foregroundColor(palette.primaryAccent)
                            }
                        }
                    }
                }
                
                Divider()
                
                Text("Numerals")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.secondary)
                
                ForEach(AtelierNumeralStyle.allCases) { style in
                    Button(action: {
                        selectedNumeralsRaw = style.rawValue
                        WKInterfaceDevice.current().play(.click)
                    }) {
                        HStack {
                            Text(style.rawValue)
                                .font(.system(size: 12))
                            Spacer()
                            if selectedNumeralsRaw == style.rawValue {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                }
                
                Divider()
                
                Text("GMT Second Time")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.secondary)
                
                ForEach(AtelierGMTCity.allCases) { city in
                    Button(action: {
                        selectedGMTRaw = city.rawValue
                        WKInterfaceDevice.current().play(.click)
                    }) {
                        HStack {
                            Text("\(city.code) · \(city.rawValue.replacingOccurrences(of: "Europe/", with: ""))")
                                .font(.system(size: 12))
                            Spacer()
                            if selectedGMTRaw == city.rawValue {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                }
                
                Button("Done") { dismiss() }
                    .tint(.orange)
                    .padding(.top, 6)
            }
            .padding(.horizontal, 6)
        }
    }
}
