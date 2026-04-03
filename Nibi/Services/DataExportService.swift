import Foundation
import UIKit

enum ExportFormat: String, CaseIterable, Identifiable {
    case csv = "CSV"
    case pdf = "PDF"
    var id: String { rawValue }
}

enum ExportRange: String, CaseIterable, Identifiable {
    case week = "Last 7 days"
    case month = "Last 30 days"
    case all = "All time"
    var id: String { rawValue }
}

enum DataExportService {

    // MARK: - CSV

    static func exportCSV(entries: [WellnessEntry]) -> URL? {
        let headers = [
            "Date", "Mood", "Sleep Hours", "Stress", "Water", "Movement (min)",
            "Meals", "Heart Rate (BPM)", "Meditation (min)", "Stretching (min)",
            "Reading (min)", "Screen Breaks", "Score", "Notes"
        ]

        var rows: [String] = [headers.joined(separator: ",")]

        for entry in entries {
            let mood = entry.moodType?.label ?? ""
            let hr = entry.averageHeartRate.map { String($0) } ?? entry.heartRateBPM.map { String($0) } ?? ""
            let notes = entry.notes.replacingOccurrences(of: "\"", with: "\"\"")

            let row = [
                entry.dateKey,
                mood,
                String(format: "%.1f", entry.sleepHours),
                String(Int(entry.stressLevel)),
                String(entry.waterGlasses),
                String(entry.movementMinutes),
                String(entry.mealsLogged),
                hr,
                String(entry.meditationMinutes),
                String(entry.stretchMinutes),
                String(entry.readingMinutes),
                String(entry.screenBreaks),
                String(entry.wellnessScore),
                "\"\(notes)\""
            ]
            rows.append(row.joined(separator: ","))
        }

        let content = rows.joined(separator: "\n")
        let fileName = "nibi_wellness_\(dateStamp()).csv"
        return writeToTemp(content: content, fileName: fileName)
    }

    // MARK: - PDF

    static func exportPDF(entries: [WellnessEntry]) -> URL? {
        let pageWidth: CGFloat = 612
        let pageHeight: CGFloat = 792
        let margin: CGFloat = 40
        let contentWidth = pageWidth - margin * 2

        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight))

        let data = renderer.pdfData { context in
            var yPos: CGFloat = 0

            func beginPageIfNeeded(requiredHeight: CGFloat = 60) {
                if yPos == 0 || yPos + requiredHeight > pageHeight - margin {
                    context.beginPage()
                    yPos = margin
                }
            }

            let titleFont = UIFont.systemFont(ofSize: 22, weight: .bold)
            let headerFont = UIFont.systemFont(ofSize: 11, weight: .semibold)
            let bodyFont = UIFont.systemFont(ofSize: 10, weight: .regular)
            let subtitleFont = UIFont.systemFont(ofSize: 12, weight: .medium)

            beginPageIfNeeded()

            let title: NSString = "Nibi Wellness Report"
            title.draw(at: CGPoint(x: margin, y: yPos), withAttributes: [
                .font: titleFont,
                .foregroundColor: UIColor(red: 0.49, green: 0.42, blue: 0.94, alpha: 1)
            ])
            yPos += 32

            let dateRange: String
            if let first = entries.first?.dateKey, let last = entries.last?.dateKey {
                dateRange = "\(first) — \(last)  ·  \(entries.count) entries"
            } else {
                dateRange = "No entries"
            }
            (dateRange as NSString).draw(at: CGPoint(x: margin, y: yPos), withAttributes: [
                .font: subtitleFont,
                .foregroundColor: UIColor.secondaryLabel
            ])
            yPos += 28

            let separator = UIBezierPath()
            separator.move(to: CGPoint(x: margin, y: yPos))
            separator.addLine(to: CGPoint(x: pageWidth - margin, y: yPos))
            UIColor.separator.setStroke()
            separator.lineWidth = 0.5
            separator.stroke()
            yPos += 12

            let columns: [(String, CGFloat)] = [
                ("Date", 70), ("Mood", 50), ("Sleep", 38), ("Stress", 38),
                ("Water", 36), ("Move", 36), ("Meals", 36), ("HR", 32),
                ("Medit.", 36), ("Stretch", 40), ("Read", 36), ("Breaks", 38), ("Score", 36)
            ]

            func drawHeaderRow() {
                var xPos = margin
                for (label, width) in columns {
                    (label as NSString).draw(
                        in: CGRect(x: xPos, y: yPos, width: width, height: 14),
                        withAttributes: [.font: headerFont, .foregroundColor: UIColor.label]
                    )
                    xPos += width
                }
                yPos += 18

                let line = UIBezierPath()
                line.move(to: CGPoint(x: margin, y: yPos))
                line.addLine(to: CGPoint(x: margin + contentWidth, y: yPos))
                UIColor.separator.setStroke()
                line.lineWidth = 0.3
                line.stroke()
                yPos += 4
            }

            beginPageIfNeeded(requiredHeight: 40)
            drawHeaderRow()

            for entry in entries {
                beginPageIfNeeded(requiredHeight: 20)

                if yPos == margin {
                    drawHeaderRow()
                }

                let mood = entry.moodType?.label ?? "—"
                let hr = entry.averageHeartRate.map { String($0) } ?? entry.heartRateBPM.map { String($0) } ?? "—"

                let values: [String] = [
                    entry.dateKey,
                    mood,
                    String(format: "%.1f", entry.sleepHours),
                    String(Int(entry.stressLevel)),
                    String(entry.waterGlasses),
                    String(entry.movementMinutes),
                    String(entry.mealsLogged),
                    hr,
                    String(entry.meditationMinutes),
                    String(entry.stretchMinutes),
                    String(entry.readingMinutes),
                    String(entry.screenBreaks),
                    String(entry.wellnessScore)
                ]

                var xPos = margin
                for (i, (_, width)) in columns.enumerated() {
                    let val = i < values.count ? values[i] : ""
                    (val as NSString).draw(
                        in: CGRect(x: xPos, y: yPos, width: width, height: 14),
                        withAttributes: [.font: bodyFont, .foregroundColor: UIColor.label]
                    )
                    xPos += width
                }
                yPos += 16
            }

            yPos += 16
            beginPageIfNeeded(requiredHeight: 30)
            let footer = "Generated by Nibi · \(dateStamp())"
            (footer as NSString).draw(at: CGPoint(x: margin, y: yPos), withAttributes: [
                .font: UIFont.systemFont(ofSize: 9, weight: .light),
                .foregroundColor: UIColor.tertiaryLabel
            ])
        }

        let fileName = "nibi_wellness_\(dateStamp()).pdf"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        do {
            try data.write(to: url)
            return url
        } catch {
            #if DEBUG
            print("PDF write error: \(error)")
            #endif
            return nil
        }
    }

    // MARK: - Helpers

    private static let dateStampFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    private static func dateStamp() -> String {
        dateStampFormatter.string(from: Date())
    }

    private static func writeToTemp(content: String, fileName: String) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        do {
            try content.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            #if DEBUG
            print("CSV write error: \(error)")
            #endif
            return nil
        }
    }
}
