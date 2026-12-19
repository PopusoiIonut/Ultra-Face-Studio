import SwiftUI

/// Updated modern French equestrian horology dial designed around the titanium Apple Watch chassis.
public struct AtelierDialView: View {
    public let date: Date
    public let palette: AtelierPalette
    public let numeralStyle: AtelierNumeralStyle
    public let gmtCity: AtelierGMTCity
    public let monogram: String
    public let batteryLevel: Double // 0.0 ... 1.0
    public let isAlwaysOnDimmed: Bool
    
    public init(
        date: Date,
        palette: AtelierPalette,
        numeralStyle: AtelierNumeralStyle = .heritageEven,
        gmtCity: AtelierGMTCity = .bucharest,
        monogram: String = "MIHAELA",
        batteryLevel: Double = 0.88,
        isAlwaysOnDimmed: Bool = false
    ) {
        self.date = date
        self.palette = palette
        self.numeralStyle = numeralStyle
        self.gmtCity = gmtCity
        self.monogram = monogram
        self.batteryLevel = min(1.0, max(0.0, batteryLevel))
        self.isAlwaysOnDimmed = isAlwaysOnDimmed
    }
    
    public var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let minSide = min(w, h)
            let dialDiameter = minSide * 0.90
            let angles = WatchHandAngles.compute(for: date, gmtTimeZone: gmtCity.timeZone)
            
            ZStack {
                // Deep Case Canvas
                (isAlwaysOnDimmed ? Color.black : palette.dialBackground)
                
                // Subtle Equestrian Saddlery Stitch Border along screen curve
                if !isAlwaysOnDimmed {
                    RoundedRectangle(cornerRadius: minSide * 0.22, style: .continuous)
                        .strokeBorder(
                            palette.primaryAccent.opacity(0.45),
                            style: StrokeStyle(lineWidth: max(1.2, minSide * 0.008), lineCap: .round, dash: [minSide * 0.032, minSide * 0.022])
                        )
                        .padding(minSide * 0.024)
                }
                
                // Main Horology Dial Assembly
                ZStack {
                    // Outer Chapter Ring
                    Circle()
                        .fill(isAlwaysOnDimmed ? Color.black : palette.outerChapterColor)
                        .frame(width: dialDiameter, height: dialDiameter)
                        .overlay(
                            Circle()
                                .stroke(palette.primaryAccent.opacity(isAlwaysOnDimmed ? 0.3 : 0.45), lineWidth: max(1, dialDiameter * 0.007))
                        )
                    
                    // Center Sunburst Guilloche Plate
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: isAlwaysOnDimmed
                                    ? [Color.black, Color.black]
                                    : [palette.dialBackground, palette.outerChapterColor.opacity(0.7)],
                                center: .center,
                                startRadius: 4,
                                endRadius: dialDiameter * 0.34
                            )
                        )
                        .frame(width: dialDiameter * 0.67, height: dialDiameter * 0.67)
                        .overlay(
                            Circle()
                                .stroke(palette.innerGuillocheRing.opacity(isAlwaysOnDimmed ? 0.25 : 0.55), lineWidth: max(0.8, dialDiameter * 0.005))
                        )
                    
                    // 60 Precision Minute Ticks + 12 Hour Markers
                    dialTickMarks(diameter: dialDiameter)
                    
                    // Numerals Layer
                    if numeralStyle != .architecturalBaton {
                        dialNumerals(diameter: dialDiameter)
                    }
                    
                    // 12 o'clock Signature Crest & Monogram
                    VStack(spacing: dialDiameter * 0.008) {
                        AtelierCrestMark(accent: palette.primaryAccent, size: dialDiameter * 0.07)
                        
                        Text(monogram.isEmpty ? "ATELIER M" : monogram.uppercased())
                            .font(.system(size: max(6.5, dialDiameter * 0.043), weight: .semibold, design: .serif))
                            .tracking(dialDiameter * 0.012)
                            .foregroundColor(isAlwaysOnDimmed ? palette.primaryAccent.opacity(0.75) : palette.numeralColor.opacity(0.9))
                            .lineLimit(1)
                    }
                    .offset(y: -dialDiameter * 0.175)
                    
                    // 9 o'clock: 24-Hour Second Timezone (GMT) Sub-Dial
                    if !isAlwaysOnDimmed {
                        gmtSubDial(diameter: dialDiameter * 0.22, angles: angles)
                            .offset(x: -dialDiameter * 0.19)
                    }
                    
                    // 3 o'clock: Framed Date Aperture
                    dateAperture(diameter: dialDiameter, angles: angles)
                        .offset(x: dialDiameter * 0.205)
                    
                    // 6 o'clock: Mechanical Power Reserve Arc (Battery)
                    if !isAlwaysOnDimmed {
                        powerReserveGauge(diameter: dialDiameter * 0.22)
                            .offset(y: dialDiameter * 0.205)
                    }
                    
                    // Hour Hand
                    HorologyHandShape(
                        length: dialDiameter * 0.255,
                        tail: dialDiameter * 0.05,
                        width: dialDiameter * 0.040
                    )
                    .fill(isAlwaysOnDimmed ? palette.primaryAccent.opacity(0.85) : palette.handBodyColor)
                    .overlay(
                        Capsule()
                            .fill(palette.handLumeColor.opacity(isAlwaysOnDimmed ? 0.5 : 0.92))
                            .frame(width: dialDiameter * 0.014, height: dialDiameter * 0.145)
                            .offset(y: -dialDiameter * 0.135)
                    )
                    .shadow(color: Color.black.opacity(0.45), radius: 2, y: 1)
                    .rotationEffect(.degrees(angles.hourDegrees))
                    
                    // Minute Hand
                    HorologyHandShape(
                        length: dialDiameter * 0.375,
                        tail: dialDiameter * 0.055,
                        width: dialDiameter * 0.030
                    )
                    .fill(isAlwaysOnDimmed ? palette.numeralColor.opacity(0.85) : palette.handBodyColor)
                    .overlay(
                        Capsule()
                            .fill(palette.handLumeColor.opacity(isAlwaysOnDimmed ? 0.45 : 0.95))
                            .frame(width: dialDiameter * 0.011, height: dialDiameter * 0.23)
                            .offset(y: -dialDiameter * 0.185)
                    )
                    .shadow(color: Color.black.opacity(0.45), radius: 2, y: 1)
                    .rotationEffect(.degrees(angles.minuteDegrees))
                    
                    // 60Hz Sweeping Seconds Hand (hidden in Always-On Display per watchOS elegance)
                    if !isAlwaysOnDimmed {
                        ZStack {
                            // Main needle
                            Capsule()
                                .fill(palette.secondHandColor)
                                .frame(width: max(1.4, dialDiameter * 0.010), height: dialDiameter * 0.46)
                                .offset(y: -dialDiameter * 0.145)
                            
                            // Counterweight horse-shoe ring near tail
                            Circle()
                                .stroke(palette.secondHandColor, lineWidth: max(1.2, dialDiameter * 0.008))
                                .frame(width: dialDiameter * 0.038, height: dialDiameter * 0.038)
                                .offset(y: dialDiameter * 0.075)
                        }
                        .shadow(color: palette.secondHandColor.opacity(0.4), radius: 2)
                        .rotationEffect(.degrees(angles.secondDegrees))
                    }
                    
                    // Center Jewel / Titanium Pinion Cap
                    Circle()
                        .fill(palette.primaryAccent)
                        .frame(width: dialDiameter * 0.052, height: dialDiameter * 0.052)
                        .overlay(
                            Circle()
                                .fill(Color.black)
                                .frame(width: dialDiameter * 0.020, height: dialDiameter * 0.020)
                        )
                }
            }
        }
        .aspectRatio(contentMode: .fit)
    }
    
    private func dialTickMarks(diameter: CGFloat) -> some View {
        ZStack {
            ForEach(0..<60, id: \.self) { tick in
                let isHour = tick % 5 == 0
                Capsule()
                    .fill(
                        isHour
                            ? palette.primaryAccent.opacity(isAlwaysOnDimmed ? 0.55 : 1.0)
                            : palette.mutedInk.opacity(isAlwaysOnDimmed ? 0.18 : 0.45)
                    )
                    .frame(
                        width: isHour ? max(1.8, diameter * 0.012) : max(0.8, diameter * 0.005),
                        height: isHour
                            ? (numeralStyle == .architecturalBaton ? diameter * 0.065 : diameter * 0.032)
                            : diameter * 0.016
                    )
                    .offset(y: -diameter * 0.455)
                    .rotationEffect(.degrees(Double(tick) * 6.0))
            }
        }
    }
    
    private func dialNumerals(diameter: CGFloat) -> some View {
        let radius = diameter * 0.372
        let hoursToShow: [Int] = numeralStyle == .fullAtelier
            ? Array(1...12)
            : [12, 2, 4, 6, 8, 10]
        
        return ZStack {
            ForEach(hoursToShow, id: \.self) { hour in
                let angleRad = (Double(hour) * 30.0 - 90.0) * .pi / 180.0
                let x = cos(angleRad) * radius
                let y = sin(angleRad) * radius
                
                Text("\(hour)")
                    .font(.system(
                        size: max(9, diameter * (hour == 12 ? 0.092 : 0.076)),
                        weight: .medium,
                        design: .serif
                    ))
                    .foregroundColor(
                        hour == 12
                            ? palette.primaryAccent.opacity(isAlwaysOnDimmed ? 0.8 : 1.0)
                            : palette.numeralColor.opacity(isAlwaysOnDimmed ? 0.55 : 0.95)
                    )
                    .offset(x: x, y: y)
            }
        }
    }
    
    private func gmtSubDial(diameter: CGFloat, angles: WatchHandAngles) -> some View {
        ZStack {
            Circle()
                .fill(palette.subDialFill)
                .frame(width: diameter, height: diameter)
                .overlay(
                    Circle().stroke(palette.primaryAccent.opacity(0.45), lineWidth: 1.0)
                )
            
            // Subtle 24H rim marker orb traveling cleanly around perimeter (never overlaps text)
            Circle()
                .fill(palette.primaryAccent)
                .frame(width: max(3.5, diameter * 0.13), height: max(3.5, diameter * 0.13))
                .shadow(color: palette.primaryAccent.opacity(0.6), radius: 2)
                .offset(y: -diameter * 0.44)
                .rotationEffect(.degrees(angles.gmt24HourDegrees))
            
            VStack(spacing: 1) {
                Text(gmtCity.code)
                    .font(.system(size: max(5.5, diameter * 0.21), weight: .heavy, design: .monospaced))
                    .foregroundColor(palette.primaryAccent)
                Text(angles.gmtDigitalString)
                    .font(.system(size: max(6.0, diameter * 0.24), weight: .bold, design: .monospaced))
                    .foregroundColor(palette.numeralColor)
            }
        }
    }
    
    private func dateAperture(diameter: CGFloat, angles: WatchHandAngles) -> some View {
        HStack(spacing: max(1.5, diameter * 0.008)) {
            Text(angles.weekdayString.prefix(2))
                .font(.system(size: max(6, diameter * 0.036), weight: .bold, design: .monospaced))
                .foregroundColor(palette.primaryAccent)
            
            Text(angles.dateNumberString)
                .font(.system(size: max(7, diameter * 0.044), weight: .heavy, design: .rounded))
                .foregroundColor(palette.numeralColor)
        }
        .padding(.horizontal, diameter * 0.022)
        .padding(.vertical, diameter * 0.012)
        .background(
            RoundedRectangle(cornerRadius: diameter * 0.018, style: .continuous)
                .fill(isAlwaysOnDimmed ? Color.black : palette.subDialFill)
                .overlay(
                    RoundedRectangle(cornerRadius: diameter * 0.018, style: .continuous)
                        .stroke(palette.primaryAccent.opacity(isAlwaysOnDimmed ? 0.35 : 0.7), lineWidth: 1)
                )
        )
    }
    
    private func powerReserveGauge(diameter: CGFloat) -> some View {
        ZStack {
            Circle()
                .trim(from: 0.18, to: 0.82)
                .stroke(palette.mutedInk.opacity(0.25), style: StrokeStyle(lineWidth: max(2, diameter * 0.09), lineCap: .round))
                .rotationEffect(.degrees(90))
                .frame(width: diameter * 0.82, height: diameter * 0.82)
            
            Circle()
                .trim(from: 0.18, to: 0.18 + 0.64 * batteryLevel)
                .stroke(
                    batteryLevel > 0.25 ? palette.primaryAccent : Color.red,
                    style: StrokeStyle(lineWidth: max(2, diameter * 0.09), lineCap: .round)
                )
                .rotationEffect(.degrees(90))
                .frame(width: diameter * 0.82, height: diameter * 0.82)
            
            Text("\(Int(batteryLevel * 100))%")
                .font(.system(size: max(5.5, diameter * 0.22), weight: .bold, design: .monospaced))
                .foregroundColor(palette.numeralColor.opacity(0.85))
        }
    }
}

/// Bespoke geometric crest mark for the dial crown (two interlocking equestrian stirrup arches).
public struct AtelierCrestMark: View {
    public let accent: Color
    public let size: CGFloat
    
    public init(accent: Color, size: CGFloat) {
        self.accent = accent
        self.size = size
    }
    
    public var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.22)
                .stroke(accent, lineWidth: max(1, size * 0.12))
                .frame(width: size * 0.72, height: size * 0.72)
                .rotationEffect(.degrees(45))
            
            Text("M")
                .font(.system(size: max(6, size * 0.48), weight: .bold, design: .serif))
                .foregroundColor(accent)
        }
        .frame(width: size, height: size)
    }
}

/// Architectural tapered hand silhouette inspired by modern luxury sports watches.
public struct HorologyHandShape: Shape {
    public let length: CGFloat
    public let tail: CGFloat
    public let width: CGFloat
    
    public func path(in rect: CGRect) -> Path {
        let cx = rect.midX
        let cy = rect.midY
        let halfBase = width * 0.5
        let tipHalf = width * 0.24
        
        var path = Path()
        path.move(to: CGPoint(x: cx - halfBase * 0.7, y: cy + tail))
        path.addLine(to: CGPoint(x: cx - halfBase, y: cy))
        path.addLine(to: CGPoint(x: cx - tipHalf, y: cy - length * 0.92))
        path.addLine(to: CGPoint(x: cx, y: cy - length))
        path.addLine(to: CGPoint(x: cx + tipHalf, y: cy - length * 0.92))
        path.addLine(to: CGPoint(x: cx + halfBase, y: cy))
        path.addLine(to: CGPoint(x: cx + halfBase * 0.7, y: cy + tail))
        path.closeSubpath()
        return path
    }
}
