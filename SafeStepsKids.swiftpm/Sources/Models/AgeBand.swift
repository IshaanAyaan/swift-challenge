import Foundation

enum AgeBand: String, Codable, CaseIterable, Identifiable {
    case fiveToSeven
    case eightToTen
    case elevenToTwelve

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .fiveToSeven: return "Ages 5-7"
        case .eightToTen: return "Ages 8-10"
        case .elevenToTwelve: return "Ages 11-12"
        }
    }
}

enum ModuleID: String, Codable, CaseIterable, Identifiable {
    case schoolDrills
    case weatherDrills
    case trickyPeople
    case lostInPublic

    var id: String { rawValue }

    var title: String {
        switch self {
        case .schoolDrills: return "School Drills"
        case .weatherDrills: return "Weather Drills"
        case .trickyPeople: return "Tricky People"
        case .lostInPublic: return "Lost in Public"
        }
    }

    var symbol: String {
        switch self {
        case .schoolDrills: return "building.2.fill"
        case .weatherDrills: return "cloud.sun.bolt.fill"
        case .trickyPeople: return "shield.lefthalf.filled"
        case .lostInPublic: return "mappin.and.ellipse"
        }
    }
}
