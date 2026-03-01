import Foundation
import SwiftData

/// Represents the 5 overlap levels for the IOS scale
enum OverlapLevel: Int, Codable, CaseIterable, Identifiable {
    case separated = 1
    case touching = 2
    case lightOverlap = 3   // ~33%
    case heavyOverlap = 4   // ~66%
    case fused = 5
    
    var id: Int { rawValue }
    
    var label: String {
        switch self {
        case .separated: "Separated"
        case .touching: "Touching"
        case .lightOverlap: "Light Overlap"
        case .heavyOverlap: "Heavy Overlap"
        case .fused: "Fused"
        }
    }

    func localizedLabel(for language: AppLanguage) -> String {
        switch (self, language) {
        case (.separated,    .french):  "Pas connecté·e"
        case (.touching,     .french):  "Un peu connecté·e"
        case (.lightOverlap, .french):  "Connecté·e"
        case (.heavyOverlap, .french):  "Très connecté·e"
        case (.fused,        .french):  "Complètement connecté·e"
        case (.separated,    .english): "Not connected"
        case (.touching,     .english): "Slightly connected"
        case (.lightOverlap, .english): "Connected"
        case (.heavyOverlap, .english): "Very connected"
        case (.fused,        .english): "Completely connected"
        }
    }
    
    /// Horizontal offset factor for circle positioning (0 = touching, positive = overlap)
    /// Values matched to reference images (Docs/image.png)
    /// Display order (reversed): fused (top) → separated (bottom touching)
    var overlapFraction: CGFloat {
        switch self {
        case .separated: 0.0         // Bottom: Just touching, no overlap
        case .touching: 0.15         // 4th: Very light overlap
        case .lightOverlap: 0.40     // 3rd: Moderate overlap
        case .heavyOverlap: 0.55     // 2nd: Strong overlap
        case .fused: 0.75            // Top: Very strong overlap
        }
    }
}

/// A single measurement within a session.
@Model
final class MeasurementModel {
    var id: UUID = UUID()
    var value: Int = 1
    var createdAt: Date = Date()
    var session: SessionModel?
    
    init(
        id: UUID = UUID(),
        value: Int = 1,
        createdAt: Date = Date()
    ) {
        // Validation: measurement value must be 1-5 (overlap levels)
        precondition((1...5).contains(value), "Measurement value must be between 1 and 5")

        self.id = id
        self.value = value
        self.createdAt = createdAt
    }
    
    /// The overlap level enum for this measurement's value
    var overlapLevel: OverlapLevel {
        OverlapLevel(rawValue: value) ?? .separated
    }
}
