import SwiftUI

/// Renders an exact 410×502px native Apple Watch Ultra Photos Watch Face wallpaper
/// with the upper third cleanly reserved for watchOS system time & date.
public struct AtelierWallpaperView: View {
    public let palette: AtelierPalette
    public let monogram: String
    public let subtitle: String
    
    public init(
        palette: AtelierPalette,
        monogram: String = "MIHAELA",
        subtitle: String = "ATELIER EDITION · ULTRA"
    ) {
        self.palette = palette
        self.monogram = monogram
        self.subtitle = subtitle
    }
    
    public var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            
            ZStack {
                // Rich gradient canvas tuned for OLED Ultra contrast
                LinearGradient(
                    colors: [
                        palette.dialBackground,
                        palette.outerChapterColor,
                        palette.dialBackground
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                // Perimeter equestrian double-saddle stitch
                RoundedRectangle(cornerRadius: w * 0.21, style: .continuous)
                    .strokeBorder(
                        palette.primaryAccent.opacity(0.65),
                        style: StrokeStyle(lineWidth: w * 0.0085, lineCap: .round, dash: [w * 0.036, w * 0.024])
                    )
                    .padding(w * 0.036)
                
                RoundedRectangle(cornerRadius: w * 0.19, style: .continuous)
                    .strokeBorder(palette.primaryAccent.opacity(0.22), lineWidth: 1)
                    .padding(w * 0.058)
                
                VStack(spacing: 0) {
                    // Upper safe zone (clear dark headroom for watchOS native Photos clock)
                    Spacer()
                        .frame(height: h * 0.34)
                    
                    // Centerpiece Equestrian Medallion
                    ZStack {
                        // Concentric guilloche rings
                        ForEach(0..<4, id: \.self) { idx in
                            Circle()
                                .stroke(
                                    palette.primaryAccent.opacity(0.18 + Double(idx) * 0.10),
                                    lineWidth: idx == 3 ? 2.0 : 1.0
                                )
                                .frame(
                                    width: w * (0.64 - CGFloat(idx) * 0.10),
                                    height: w * (0.64 - CGFloat(idx) * 0.10)
                                )
                        }
                        
                        // 12 Subtle compass ticks on the medallion
                        ForEach(0..<12, id: \.self) { tick in
                            Capsule()
                                .fill(palette.primaryAccent.opacity(tick % 3 == 0 ? 0.95 : 0.45))
                                .frame(width: tick % 3 == 0 ? 2.8 : 1.4, height: tick % 3 == 0 ? 12 : 7)
                                .offset(y: -w * 0.285)
                                .rotationEffect(.degrees(Double(tick) * 30.0))
                        }
                        
                        VStack(spacing: w * 0.025) {
                            AtelierCrestMark(accent: palette.primaryAccent, size: w * 0.17)
                            
                            Text(monogram.isEmpty ? "MIHAELA" : monogram.uppercased())
                                .font(.system(size: w * 0.068, weight: .semibold, design: .serif))
                                .tracking(w * 0.018)
                                .foregroundColor(palette.numeralColor)
                                .lineLimit(1)
                        }
                    }
                    
                    Spacer()
                    
                    // Bottom hallmark stamp
                    VStack(spacing: 4) {
                        Capsule()
                            .fill(palette.primaryAccent.opacity(0.55))
                            .frame(width: w * 0.16, height: 1.5)
                        
                        Text(subtitle.uppercased())
                            .font(.system(size: max(8, w * 0.026), weight: .bold, design: .monospaced))
                            .tracking(2.2)
                            .foregroundColor(palette.mutedInk)
                    }
                    .padding(.bottom, h * 0.085)
                }
            }
        }
        .aspectRatio(410.0 / 502.0, contentMode: .fit)
    }
}
