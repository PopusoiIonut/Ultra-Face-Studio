import SwiftUI

/// Four curated Parisian equestrian & Ultra-titanium luxury dial palettes.
public enum AtelierPalette: String, CaseIterable, Identifiable, Codable, Sendable {
    case hermitageTangerine = "Hermitage Orange"
    case etoupeRose = "Étoupe & Rose"
    case ultraNightflight = "Ultra Nightflight"
    case grandFeuCream = "Grand Feu Cream"
    
    public var id: String { rawValue }
    
    public var shortTag: String {
        switch self {
        case .hermitageTangerine: return "TANGERINE"
        case .etoupeRose: return "ÉTOUPE"
        case .ultraNightflight: return "NIGHTFLIGHT"
        case .grandFeuCream: return "GRAND FEU"
        }
    }
    
    public var dialBackground: Color {
        switch self {
        case .hermitageTangerine: return Color(red: 0.04, green: 0.04, blue: 0.05)
        case .etoupeRose: return Color(red: 0.14, green: 0.13, blue: 0.12)
        case .ultraNightflight: return Color(red: 0.03, green: 0.06, blue: 0.12)
        case .grandFeuCream: return Color(red: 0.95, green: 0.92, blue: 0.87)
        }
    }
    
    public var outerChapterColor: Color {
        switch self {
        case .hermitageTangerine: return Color(red: 0.08, green: 0.07, blue: 0.07)
        case .etoupeRose: return Color(red: 0.24, green: 0.21, blue: 0.19)
        case .ultraNightflight: return Color(red: 0.06, green: 0.10, blue: 0.18)
        case .grandFeuCream: return Color(red: 0.90, green: 0.86, blue: 0.79)
        }
    }
    
    public var innerGuillocheRing: Color {
        switch self {
        case .hermitageTangerine: return Color(red: 1.0, green: 0.42, blue: 0.08)
        case .etoupeRose: return Color(red: 0.88, green: 0.71, blue: 0.56)
        case .ultraNightflight: return Color(red: 0.18, green: 0.42, blue: 0.75)
        case .grandFeuCream: return Color(red: 0.43, green: 0.24, blue: 0.13)
        }
    }
    
    public var primaryAccent: Color {
        switch self {
        case .hermitageTangerine: return Color(red: 1.0, green: 0.42, blue: 0.08) // Signature Burnt Tangerine
        case .etoupeRose: return Color(red: 0.90, green: 0.73, blue: 0.58)         // Warm Rose Gold
        case .ultraNightflight: return Color(red: 1.0, green: 0.34, blue: 0.09)   // International Ultra Orange
        case .grandFeuCream: return Color(red: 0.48, green: 0.25, blue: 0.12)     // Bridle Chestnut
        }
    }
    
    public var secondHandColor: Color {
        switch self {
        case .hermitageTangerine: return Color(red: 1.0, green: 0.44, blue: 0.10)
        case .etoupeRose: return Color(red: 0.92, green: 0.74, blue: 0.58)
        case .ultraNightflight: return Color(red: 1.0, green: 0.36, blue: 0.10)
        case .grandFeuCream: return Color(red: 0.10, green: 0.24, blue: 0.48)    // Heat-Blued Steel
        }
    }
    
    public var numeralColor: Color {
        switch self {
        case .hermitageTangerine: return Color(red: 0.98, green: 0.95, blue: 0.90)
        case .etoupeRose: return Color(red: 0.96, green: 0.91, blue: 0.86)
        case .ultraNightflight: return Color(red: 0.92, green: 0.95, blue: 1.0)
        case .grandFeuCream: return Color(red: 0.14, green: 0.11, blue: 0.10)
        }
    }
    
    public var handBodyColor: Color {
        switch self {
        case .hermitageTangerine: return Color(red: 0.95, green: 0.94, blue: 0.92)
        case .etoupeRose: return Color(red: 0.92, green: 0.76, blue: 0.62)
        case .ultraNightflight: return Color(red: 0.94, green: 0.96, blue: 1.0)
        case .grandFeuCream: return Color(red: 0.16, green: 0.13, blue: 0.11)
        }
    }
    
    public var handLumeColor: Color {
        switch self {
        case .hermitageTangerine: return Color(red: 1.0, green: 0.96, blue: 0.86)
        case .etoupeRose: return Color(red: 1.0, green: 0.97, blue: 0.92)
        case .ultraNightflight: return Color(red: 0.80, green: 0.96, blue: 1.0)
        case .grandFeuCream: return Color(red: 0.99, green: 0.98, blue: 0.94)
        }
    }
    
    public var subDialFill: Color {
        switch self {
        case .hermitageTangerine: return Color(red: 0.09, green: 0.09, blue: 0.10)
        case .etoupeRose: return Color(red: 0.19, green: 0.17, blue: 0.16)
        case .ultraNightflight: return Color(red: 0.05, green: 0.09, blue: 0.17)
        case .grandFeuCream: return Color(red: 0.89, green: 0.85, blue: 0.78)
        }
    }
    
    public var mutedInk: Color {
        switch self {
        case .grandFeuCream: return Color(red: 0.42, green: 0.35, blue: 0.29)
        default: return Color.white.opacity(0.55)
        }
    }
}

/// Dial typography / numeral geometry variants.
public enum AtelierNumeralStyle: String, CaseIterable, Identifiable, Codable, Sendable {
    case heritageEven = "2·4·6·8·10·12"
    case fullAtelier = "All 1–12"
    case architecturalBaton = "Minimal Baton"
    
    public var id: String { rawValue }
}

/// Second timezone preset for the 24H GMT complication sub-dial.
public enum AtelierGMTCity: String, CaseIterable, Identifiable, Codable, Sendable {
    case bucharest = "Europe/Bucharest"
    case london = "Europe/London"
    case paris = "Europe/Paris"
    
    public var id: String { rawValue }
    
    public var code: String {
        switch self {
        case .bucharest: return "BUH"
        case .london: return "LDN"
        case .paris: return "PAR"
        }
    }
    
    public var timeZone: TimeZone {
        TimeZone(identifier: rawValue) ?? .current
    }
}

/// Pure time trigonometry calculator separated for deterministic unit/UI behavior.
public struct WatchHandAngles: Equatable, Sendable {
    public let hourDegrees: Double
    public let minuteDegrees: Double
    public let secondDegrees: Double
    public let gmt24HourDegrees: Double
    public let gmtDigitalString: String
    public let dateNumberString: String
    public let weekdayString: String
    
    public static func compute(
        for date: Date,
        localCalendar: Calendar = .current,
        gmtTimeZone: TimeZone = TimeZone(identifier: "Europe/Bucharest") ?? .current
    ) -> WatchHandAngles {
        let comps = localCalendar.dateComponents([.hour, .minute, .second, .nanosecond, .day, .weekday], from: date)
        let hour = Double(comps.hour ?? 0)
        let minute = Double(comps.minute ?? 0)
        let second = Double(comps.second ?? 0) + Double(comps.nanosecond ?? 0) / 1_000_000_000.0
        
        let secondDeg = (second / 60.0) * 360.0
        let minuteDeg = ((minute + second / 60.0) / 60.0) * 360.0
        let hourDeg = (((hour.truncatingRemainder(dividingBy: 12.0)) + (minute + second / 60.0) / 60.0) / 12.0) * 360.0
        
        var gmtCal = Calendar(identifier: .gregorian)
        gmtCal.timeZone = gmtTimeZone
        let gmtComps = gmtCal.dateComponents([.hour, .minute], from: date)
        let gmtH = Double(gmtComps.hour ?? 0)
        let gmtM = Double(gmtComps.minute ?? 0)
        let gmtDeg = ((gmtH + gmtM / 60.0) / 24.0) * 360.0
        
        let gmtText = String(format: "%02d:%02d", Int(gmtH), Int(gmtM))
        let dayNum = String(format: "%02d", comps.day ?? 1)
        
        let df = DateFormatter()
        df.dateFormat = "EEE"
        let weekday = df.string(from: date).uppercased()
        
        return WatchHandAngles(
            hourDegrees: hourDeg,
            minuteDegrees: minuteDeg,
            secondDegrees: secondDeg,
            gmt24HourDegrees: gmtDeg,
            gmtDigitalString: gmtText,
            dateNumberString: dayNum,
            weekdayString: weekday
        )
    }
}
