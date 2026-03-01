import Foundation
import SwiftData

/// Represents a single measurement session containing multiple measurements.
/// Each session is associated with a device and can be synced via CloudKit.
@Model
final class SessionModel {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var deviceName: String = ""
    var deviceCustomId: String = ""
    var participantCode: String = ""

    @Relationship(deleteRule: .cascade, inverse: \MeasurementModel.session)
    var measurements: [MeasurementModel]? = []

    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        deviceName: String = "",
        deviceCustomId: String = "",
        participantCode: String = ""
    ) {
        // Validation: device name cannot be empty
        precondition(!deviceName.isEmpty, "Device name cannot be empty")

        // Validation: custom ID length
        precondition(deviceCustomId.count <= 50, "Device custom ID cannot exceed 50 characters")

        self.id = id
        self.createdAt = createdAt
        self.deviceName = deviceName
        self.deviceCustomId = deviceCustomId
        self.participantCode = participantCode
    }
    
    /// Display name: custom ID if set, otherwise device name
    var displayDeviceName: String {
        deviceCustomId.isEmpty ? deviceName : deviceCustomId
    }
    
    /// Number of measurements in this session
    var measurementCount: Int {
        (measurements ?? []).count
    }
    
    /// Sorted measurements by creation date
    var sortedMeasurements: [MeasurementModel] {
        (measurements ?? []).sorted { $0.createdAt < $1.createdAt }
    }
}
