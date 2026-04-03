import Foundation
import HealthKit
import Observation

@Observable
final class HeartRateService {

    var latestBPM: Int?
    var restingBPM: Int?
    var todayReadings: [HeartRateReading] = []
    var isAuthorized = false
    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    private let healthStore = HKHealthStore()
    private let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
    private let restingHeartRateType = HKQuantityType.quantityType(forIdentifier: .restingHeartRate)!

    func requestAuthorization() async {
        guard isAvailable else { return }

        let typesToRead: Set<HKObjectType> = [heartRateType, restingHeartRateType]

        do {
            try await healthStore.requestAuthorization(toShare: [], read: typesToRead)
            isAuthorized = true
            await fetchLatestHeartRate()
            await fetchRestingHeartRate()
            await fetchTodayReadings()
        } catch {
            print("HealthKit authorization failed: \(error)")
        }
    }

    func fetchLatestHeartRate() async {
        guard isAuthorized else { return }

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let predicate = HKQuery.predicateForSamples(
            withStart: Calendar.current.date(byAdding: .hour, value: -24, to: Date()),
            end: Date(),
            options: .strictEndDate
        )

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKSampleQuery(
                sampleType: heartRateType,
                predicate: predicate,
                limit: 1,
                sortDescriptors: [sortDescriptor]
            ) { [weak self] _, samples, _ in
                guard let sample = samples?.first as? HKQuantitySample else {
                    continuation.resume()
                    return
                }
                let bpm = Int(sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute())))
                DispatchQueue.main.async {
                    self?.latestBPM = bpm
                }
                continuation.resume()
            }
            healthStore.execute(query)
        }
    }

    func fetchRestingHeartRate() async {
        guard isAuthorized else { return }

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let predicate = HKQuery.predicateForSamples(
            withStart: Calendar.current.date(byAdding: .day, value: -7, to: Date()),
            end: Date(),
            options: .strictEndDate
        )

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKSampleQuery(
                sampleType: restingHeartRateType,
                predicate: predicate,
                limit: 1,
                sortDescriptors: [sortDescriptor]
            ) { [weak self] _, samples, _ in
                guard let sample = samples?.first as? HKQuantitySample else {
                    continuation.resume()
                    return
                }
                let bpm = Int(sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute())))
                DispatchQueue.main.async {
                    self?.restingBPM = bpm
                }
                continuation.resume()
            }
            healthStore.execute(query)
        }
    }

    func fetchTodayReadings() async {
        guard isAuthorized else { return }

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())

        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictEndDate
        )
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: true)

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKSampleQuery(
                sampleType: heartRateType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sortDescriptor]
            ) { [weak self] _, samples, _ in
                let readings = (samples as? [HKQuantitySample])?.map { sample in
                    HeartRateReading(
                        bpm: Int(sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))),
                        timestamp: sample.endDate
                    )
                } ?? []
                DispatchQueue.main.async {
                    self?.todayReadings = readings
                }
                continuation.resume()
            }
            healthStore.execute(query)
        }
    }

    func startObserving() {
        guard isAuthorized else { return }

        let query = HKObserverQuery(sampleType: heartRateType, predicate: nil) { [weak self] _, _, _ in
            Task { @MainActor in
                await self?.fetchLatestHeartRate()
                await self?.fetchTodayReadings()
            }
        }
        healthStore.execute(query)
    }

    // MARK: - Computed

    var todayAverageBPM: Int? {
        guard !todayReadings.isEmpty else { return nil }
        let total = todayReadings.reduce(0) { $0 + $1.bpm }
        return total / todayReadings.count
    }

    var todayMinBPM: Int? {
        todayReadings.map(\.bpm).min()
    }

    var todayMaxBPM: Int? {
        todayReadings.map(\.bpm).max()
    }

    var heartRateZone: HeartRateZone {
        guard let bpm = latestBPM else { return .unknown }
        switch bpm {
        case ..<60: return .resting
        case 60..<100: return .normal
        case 100..<140: return .elevated
        case 140..<170: return .high
        default: return .max
        }
    }

    var contextSummary: String {
        var parts: [String] = []
        if let bpm = latestBPM {
            parts.append("Latest heart rate: \(bpm) BPM (\(heartRateZone.label))")
        }
        if let resting = restingBPM {
            parts.append("Resting heart rate: \(resting) BPM")
        }
        if let avg = todayAverageBPM {
            parts.append("Today's average HR: \(avg) BPM")
        }
        if let min = todayMinBPM, let max = todayMaxBPM {
            parts.append("Today's HR range: \(min)–\(max) BPM")
        }
        return parts.joined(separator: "\n")
    }
}

struct HeartRateReading: Identifiable {
    let id = UUID()
    let bpm: Int
    let timestamp: Date
}

enum HeartRateZone {
    case unknown, resting, normal, elevated, high, max

    var label: String {
        switch self {
        case .unknown: "No data"
        case .resting: "Resting"
        case .normal: "Normal"
        case .elevated: "Elevated"
        case .high: "High"
        case .max: "Peak"
        }
    }

    var emoji: String {
        switch self {
        case .unknown: "💤"
        case .resting: "😴"
        case .normal: "💚"
        case .elevated: "💛"
        case .high: "🧡"
        case .max: "❤️‍🔥"
        }
    }
}
