import Foundation
import SwiftData
import UIKit

/// Handles exporting sessions to CSV, TSV, and JSON formats
enum ExportService {
    
    enum ExportFormat: String, CaseIterable, Identifiable {
        case csv = "CSV"
        case tsv = "TSV"
        case json = "JSON"
        
        var id: String { rawValue }
        
        var fileExtension: String {
            switch self {
            case .csv: "csv"
            case .tsv: "tsv"
            case .json: "json"
            }
        }
        
        var mimeType: String {
            switch self {
            case .csv: "text/csv"
            case .tsv: "text/tab-separated-values"
            case .json: "application/json"
            }
        }
    }
    
    // MARK: - Export single session
    
    static func export(session: SessionModel, format: ExportFormat) -> Data? {
        switch format {
        case .csv: exportCSV(sessions: [session])
        case .tsv: exportTSV(sessions: [session])
        case .json: exportJSON(sessions: [session])
        }
    }
    
    // MARK: - Export multiple sessions
    
    static func exportAll(sessions: [SessionModel], format: ExportFormat) -> Data? {
        switch format {
        case .csv: exportCSV(sessions: sessions)
        case .tsv: exportTSV(sessions: sessions)
        case .json: exportJSON(sessions: sessions)
        }
    }
    
    // MARK: - CSV
    
    private static func exportCSV(sessions: [SessionModel]) -> Data? {
        exportDelimited(sessions: sessions, delimiter: ",")
    }
    
    // MARK: - TSV
    
    private static func exportTSV(sessions: [SessionModel]) -> Data? {
        exportDelimited(sessions: sessions, delimiter: "\t")
    }
    
    private static func exportDelimited(sessions: [SessionModel], delimiter: String) -> Data? {
        var lines: [String] = []

        // Header
        let headers = ["session_id", "session_date", "device_name", "participant_code",
                       "measurement_index", "value", "label", "timestamp"]
        lines.append(headers.joined(separator: delimiter))

        // Data rows
        for session in sessions {
            let sorted = session.sortedMeasurements
            for (index, measurement) in sorted.enumerated() {
                let row = [
                    escapeCSVField(session.id.uuidString, delimiter: delimiter),
                    escapeCSVField(ISO8601DateFormatter().string(from: session.createdAt), delimiter: delimiter),
                    escapeCSVField(session.displayDeviceName, delimiter: delimiter),
                    escapeCSVField(session.participantCode.isEmpty ? "Guest" : session.participantCode, delimiter: delimiter),
                    escapeCSVField("\(index + 1)", delimiter: delimiter),
                    escapeCSVField("\(measurement.value)", delimiter: delimiter),
                    escapeCSVField(measurement.overlapLevel.label, delimiter: delimiter),
                    escapeCSVField(ISO8601DateFormatter().string(from: measurement.createdAt), delimiter: delimiter)
                ]
                lines.append(row.joined(separator: delimiter))
            }
        }

        return lines.joined(separator: "\n").data(using: .utf8)
    }

    /// Escape a CSV/TSV field if it contains special characters
    /// - Parameters:
    ///   - field: The field value to escape
    ///   - delimiter: The delimiter being used (comma or tab)
    /// - Returns: Properly escaped field (quoted if necessary)
    private static func escapeCSVField(_ field: String, delimiter: String) -> String {
        // If field contains delimiter, quotes, or newlines, wrap in quotes and escape internal quotes
        if field.contains(delimiter) || field.contains("\"") || field.contains("\n") || field.contains("\r") {
            let escaped = field.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(escaped)\""
        }
        return field
    }
    
    // MARK: - JSON
    
    private static func exportJSON(sessions: [SessionModel]) -> Data? {
        let formatter = ISO8601DateFormatter()
        
        let sessionsArray: [[String: Any]] = sessions.map { session in
            let measurements: [[String: Any]] = session.sortedMeasurements.enumerated().map { index, m in
                [
                    "index": index + 1,
                    "value": m.value,
                    "label": m.overlapLevel.label,
                    "timestamp": formatter.string(from: m.createdAt)
                ]
            }
            return [
                "id": session.id.uuidString,
                "date": formatter.string(from: session.createdAt),
                "device_name": session.displayDeviceName,
                "participant_code": session.participantCode.isEmpty ? "Guest" : session.participantCode,
                "measurement_count": session.measurementCount,
                "measurements": measurements
            ]
        }
        
        let root: [String: Any] = [
            "export_date": formatter.string(from: Date()),
            "sessions": sessionsArray
        ]
        
        return try? JSONSerialization.data(withJSONObject: root, options: [.prettyPrinted, .sortedKeys])
    }
    
    // MARK: - File URL generation
    
    static func writeToTempFile(data: Data, fileName: String, format: ExportFormat) -> URL? {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent("\(fileName).\(format.fileExtension)")
        do {
            try data.write(to: fileURL)
            return fileURL
        } catch {
            return nil
        }
    }
}
