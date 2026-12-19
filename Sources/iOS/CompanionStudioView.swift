import SwiftUI
import Photos
import UIKit

enum PreviewSurfaceMode: String, CaseIterable, Identifiable {
    case liveWatchApp = "Live Timepiece"
    case photosWatchFace = "Photos Face"
    
    var id: String { rawValue }
}

struct CompanionStudioView: View {
    @ObservedObject private var bridge = AtelierConnectivityBridge.shared
    
    @State private var previewMode: PreviewSurfaceMode = .liveWatchApp
    @State private var previewAOD: Bool = false
    @State private var saveFeedback: String? = nil
    @State private var showingSetupGuide: Bool = false
    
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
        NavigationStack {
            ZStack {
                Color(red: 0.04, green: 0.04, blue: 0.05).ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 18) {
                        // Mode Switcher (Live Sweeping Watch App vs Native Photos Watch Face)
                        Picker("Preview Mode", selection: $previewMode) {
                            ForEach(PreviewSurfaceMode.allCases) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal)
                        
                        // Simulated Apple Watch Ultra Titanium Frame
                        ZStack {
                            // Brushed Grade-5 Titanium Bezel
                            RoundedRectangle(cornerRadius: 48, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(white: 0.48), Color(white: 0.30), Color(white: 0.42)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 244, height: 294)
                                .shadow(color: activePalette.primaryAccent.opacity(0.22), radius: 22, y: 8)
                            
                            // Side Digital Crown & Action Button silhouette
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(white: 0.42))
                                .frame(width: 8, height: 34)
                                .offset(x: 124, y: -42)
                            
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color(red: 1.0, green: 0.42, blue: 0.08))
                                .frame(width: 6, height: 26)
                                .offset(x: -123, y: -18)
                            
                            // Inner OLED Display Area (410x502 Ultra Aspect)
                            ZStack {
                                if previewMode == .liveWatchApp {
                                    TimelineView(.animation(minimumInterval: previewAOD ? 1.0 : 1.0 / 60.0)) { context in
                                        AtelierDialView(
                                            date: context.date,
                                            palette: activePalette,
                                            numeralStyle: activeNumeralStyle,
                                            gmtCity: activeGMTCity,
                                            monogram: bridge.monogram,
                                            batteryLevel: 0.92,
                                            isAlwaysOnDimmed: previewAOD
                                        )
                                    }
                                } else {
                                    ZStack(alignment: .topTrailing) {
                                        AtelierWallpaperView(palette: activePalette, monogram: bridge.monogram)
                                        
                                        // System Clock Placement Mockup
                                        VStack(alignment: .trailing, spacing: 0) {
                                            Text("SAT 19")
                                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                                .foregroundColor(activePalette.primaryAccent)
                                            Text(Date(), style: .time)
                                                .font(.system(size: 32, weight: .light, design: .rounded))
                                                .foregroundColor(activePalette.numeralColor)
                                        }
                                        .padding(.top, 14)
                                        .padding(.trailing, 18)
                                    }
                                }
                            }
                            .frame(width: 214, height: 262)
                            .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 40, style: .continuous)
                                    .stroke(Color.black, lineWidth: 5)
                            )
                        }
                        .padding(.top, 4)
                        
                        if let feedback = saveFeedback {
                            Text(feedback)
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(.black)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(activePalette.primaryAccent))
                        }
                        
                        // Customization Panel
                        VStack(alignment: .leading, spacing: 14) {
                            Text("PALETTE")
                                .font(.system(size: 10, weight: .black, design: .monospaced))
                                .foregroundColor(activePalette.primaryAccent)
                            
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                ForEach(AtelierPalette.allCases) { palette in
                                    Button(action: {
                                        bridge.paletteRaw = palette.rawValue
                                    }) {
                                        HStack(spacing: 7) {
                                            Circle()
                                                .fill(palette.primaryAccent)
                                                .frame(width: 12, height: 12)
                                                .overlay(Circle().stroke(Color.white.opacity(0.4), lineWidth: 1))
                                            Text(palette.rawValue)
                                                .font(.system(size: 11.5, weight: .semibold))
                                                .foregroundColor(.white)
                                                .lineLimit(1)
                                                .minimumScaleFactor(0.8)
                                            Spacer(minLength: 0)
                                        }
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 10)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(bridge.paletteRaw == palette.rawValue ? palette.primaryAccent.opacity(0.22) : Color(white: 0.12))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 10)
                                                        .stroke(bridge.paletteRaw == palette.rawValue ? palette.primaryAccent : Color(white: 0.22), lineWidth: 1)
                                                )
                                        )
                                    }
                                }
                            }
                            
                            // Dial Typography & GMT
                            if previewMode == .liveWatchApp {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("NUMERALS & GMT ZONE")
                                        .font(.system(size: 10, weight: .black, design: .monospaced))
                                        .foregroundColor(activePalette.primaryAccent)
                                    
                                    Picker("Numerals", selection: $bridge.numeralsRaw) {
                                        ForEach(AtelierNumeralStyle.allCases) { style in
                                            Text(style.rawValue).tag(style.rawValue)
                                        }
                                    }
                                    .pickerStyle(.segmented)
                                    
                                    Picker("GMT City", selection: $bridge.gmtRaw) {
                                        ForEach(AtelierGMTCity.allCases) { city in
                                            Text(city.code).tag(city.rawValue)
                                        }
                                    }
                                    .pickerStyle(.segmented)
                                    
                                    Toggle("Preview Always-On Dimmed Display", isOn: $previewAOD)
                                        .font(.system(size: 13, weight: .medium))
                                        .tint(activePalette.primaryAccent)
                                        .padding(.top, 4)
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 6) {
                                Text("PERSONAL MONOGRAM")
                                    .font(.system(size: 10, weight: .black, design: .monospaced))
                                    .foregroundColor(activePalette.primaryAccent)
                                
                                TextField("Monogram (e.g. MIHAELA)", text: $bridge.monogram)
                                    .textInputAutocapitalization(.characters)
                                    .padding(10)
                                    .background(RoundedRectangle(cornerRadius: 10).fill(Color(white: 0.12)))
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color(red: 0.08, green: 0.09, blue: 0.11)))
                        .padding(.horizontal)
                        
                        // Export Native Photos Watch Face Button (410x502 Ultra Native)
                        VStack(spacing: 10) {
                            Button(action: exportWatchFaceWallpaperToPhotos) {
                                HStack(spacing: 8) {
                                    Image(systemName: "applewatch.watchface")
                                    Text("SAVE 410×502 PHOTOS WATCH FACE")
                                        .font(.system(size: 12, weight: .black, design: .monospaced))
                                }
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(RoundedRectangle(cornerRadius: 12).fill(activePalette.primaryAccent))
                            }
                            
                            Button(action: { showingSetupGuide = true }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "questionmark.circle")
                                    Text("HOW TO PUT THIS ON MIHAELA'S ULTRA")
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(activePalette.primaryAccent)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(activePalette.primaryAccent.opacity(0.45), lineWidth: 1)
                                )
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 24)
                    }
                    .padding(.top, 8)
                }
            }
            .navigationTitle("ATELIER MIHAELA")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingSetupGuide) {
                UltraSetupGuideSheet(accent: activePalette.primaryAccent)
            }
        }
    }
    
    private func exportWatchFaceWallpaperToPhotos() {
        let renderer = ImageRenderer(
            content: AtelierWallpaperView(palette: activePalette, monogram: bridge.monogram)
                .frame(width: 410, height: 502)
        )
        renderer.scale = 2.0 // Sharp 820x1004 retina asset for Watch Photos Face
        
        guard let image = renderer.uiImage else {
            showToast("Render failed")
            return
        }
        
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                Task { @MainActor in
                    showToast("Enable Photos Add permission in Settings")
                }
                return
            }
            
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }) { success, _ in
                Task { @MainActor in
                    if success {
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        showToast("Saved \(activePalette.shortTag) Watch Face to Photos!")
                    } else {
                        showToast("Could not save image to Photos")
                    }
                }
            }
        }
    }
    
    private func showToast(_ text: String) {
        saveFeedback = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
            if saveFeedback == text {
                saveFeedback = nil
            }
        }
    }
}

private struct UltraSetupGuideSheet: View {
    let accent: Color
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    guideCard(
                        step: "OPTION A · LIVE 60HZ WATCH APP (RECOMMENDED)",
                        details: "1. Install Atelier Mihaela onto Mihaela's paired iPhone & Apple Watch Ultra from Xcode.\n2. On her iPhone Watch App go to: General → Return to Clock → Atelier Mihaela → After 1 Hour.\n3. Rotate the Digital Crown to switch luxury colorways live, or long-press the dial to set Bucharest GMT & numeral style."
                    )
                    
                    guideCard(
                        step: "OPTION B · PERMANENT SYSTEM PHOTOS FACE",
                        details: "1. Tap 'SAVE 410×502 PHOTOS WATCH FACE' in this app for your favorite theme.\n2. Open Photos on Mihaela's iPhone → tap Share → Create Watch Face → Photos Watch Face.\n3. Choose 'Top' time placement so Apple's native clock sits cleanly inside the upper leather-stitched arch!"
                    )
                }
                .padding()
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Setup Guide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(accent)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func guideCard(step: String, details: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(step)
                .font(.system(size: 11, weight: .black, design: .monospaced))
                .foregroundColor(accent)
            Text(details)
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.85))
                .lineSpacing(4)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(white: 0.12)))
    }
}
