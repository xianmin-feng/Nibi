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

    // Auto-sync data
    var todaySteps: Int = 0
    var todaySleepHours: Double = 0
    var todayMindfulMinutes: Int = 0
    var todayActiveMinutes: Int = 0

    private let healthStore = HKHealthStore()
    private let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
    private let restingHeartRateType = HKQuantityType.quantityType(forIdentifier: .restingHeartRate)!
    private let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
    private let sleepType = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis)!
    private let mindfulType = HKCategoryType.categoryType(forIdentifier: .mindfulSession)!
    private let activeEnergyType = HKQuantityType.quantityType(forIdentifier: .appleExerciseTime)!

    func requestAuthorization() async {
        guard isAvailable else { return }

        let typesToRead: Set<HKObjectType> = [
            heartRateType,
            restingHeartRateType,
            stepType,
            sleepType,
            mindfulType,
            activeEnergyType,
        ]

        do {
            try await healthStore.requestAuthorization(toShare: [], read: typesToRead)
            isAuthorized = true
            await fetchLatestHeartRate()
            await fetchRestingHeartRate()
            await fetchTodayReadings()
            await fetchTodaySteps()
            await fetchTodaySleep()
            await fetchTodayMindfulMinutes()
            await fetchTodayActiveMinutes()
        } catch {
            print("HealthKit authorization failed: \(error)")
        }
    }

    // MARK: - Heart Rate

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

    // MARK: - Steps

    func fetchTodaySteps() async {
        guard isAuthorized else { return }

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKStatisticsQuery(
                quantityType: stepType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { [weak self] _, statistics, _ in
                let steps = Int(statistics?.sumQuantity()?.doubleValue(for: .count()) ?? 0)
                DispatchQueue.main.async {
                    self?.todaySteps = steps
                }
                continuation.resume()
            }
            healthStore.execute(query)
        }
    }

    // MARK: - Sleep

    func fetchTodaySleep() async {
        guard isAuthorized else { return }

        // Sleep samples typically span overnight, so look back from 6 PM yesterday
        let calendar = Calendar.current
        let now = Date()
        var startComponents = calendar.dateComponents([.year, .month, .day], from: now)
        startComponents.hour = 0
        let startOfDay = calendar.date(from: startComponents) ?? calendar.startOfDay(for: now)
        let yesterday6PM = calendar.date(byAdding: .hour, value: -6, to: startOfDay)!

        let predicate = HKQuery.predicateForSamples(withStart: yesterday6PM, end: now, options: .strictEndDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKSampleQuery(
                sampleType: sleepType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sortDescriptor]
            ) { [weak self] _, samples, _ in
                guard let samples = samples as? [HKCategorySample] else {
                    continuation.resume()
                    return
                }
                // Count asleep stages (not "inBed" which includes awake time)
                let asleepValues: Set<Int> = [
                    HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue,
                    HKCategoryValueSleepAnalysis.asleepCore.rawValue,
                    HKCategoryValueSleepAnalysis.asleepDeep.rawValue,
                    HKCategoryValueSleepAnalysis.asleepREM.rawValue,
                ]
                let totalSeconds = samples
                    .filter { asleepValues.contains($0.value) }
                    .reduce(0.0) { $0 + $1.endDate.timeIntervalSince($1.startDate) }
                let hours = totalSeconds / 3600.0

                DispatchQueue.main.async {
                    self?.todaySleepHours = (hours * 10).rounded() / 10 // round to 0.1
                }
                continuation.resume()
            }
            healthStore.execute(query)
        }
    }

    // MARK: - Mindful Minutes

    func fetchTodayMindfulMinutes() async {
        guard isAuthorized else { return }

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKSampleQuery(
                sampleType: mindfulType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sortDescriptor]
            ) { [weak self] _, samples, _ in
                let totalSeconds = (samples as? [HKCategorySample])?.reduce(0.0) {
                    $0 + $1.endDate.timeIntervalSince($1.startDate)
                } ?? 0
                let minutes = Int(totalSeconds / 60)
                DispatchQueue.main.async {
                    self?.todayMindfulMinutes = minutes
                }
                continuation.resume()
            }
            healthStore.execute(query)
        }
    }

    // MARK: - Active Minutes (Apple Exercise Time)

    func fetchTodayActiveMinutes() async {
        guard isAuthorized else { return }

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKStatisticsQuery(
                quantityType: activeEnergyType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { [weak self] _, statistics, _ in
                let minutes = Int(statistics?.sumQuantity()?.doubleValue(for: .minute()) ?? 0)
                DispatchQueue.main.async {
                    self?.todayActiveMinutes = minutes
                }
                continuation.resume()
            }
            healthStore.execute(query)
        }
    }

    // MARK: - Auto-Sync to WellnessStore

    /// Writes HealthKit data into the wellness entry for today.
    /// Call this after fetching all data. Only overwrites if HealthKit has a higher value
    /// (preserves any manual entries the user made).
    func syncToStore(_ store: WellnessStore) {
        let entry = store.todayEntry

        // Sleep: use HealthKit if it has data and is more than what's manually logged
        if todaySleepHours > 0 && todaySleepHours > entry.sleepHours {
            entry.sleepHours = todaySleepHours
        }

        // Movement: prefer Apple Exercise Time, fall back to step-based estimate
        let bestMovement = todayActiveMinutes > 0 ? todayActiveMinutes : estimatedActiveMinutesFromSteps
        if bestMovement > 0 && bestMovement > entry.movementMinutes {
            entry.movementMinutes = bestMovement
        }

        // Meditation: use HealthKit mindful minutes if higher
        if todayMindfulMinutes > 0 && todayMindfulMinutes > entry.meditationMinutes {
            entry.meditationMinutes = todayMindfulMinutes
        }

        // Heart rate: sync readings
        if let bpm = latestBPM {
            entry.heartRateBPM = bpm
        }
        if !todayReadings.isEmpty {
            entry.heartRateReadings = todayReadings.map(\.bpm)
        }
    }

    // MARK: - Refresh All

    func refreshAll() async {
        await fetchLatestHeartRate()
        await fetchRestingHeartRate()
        await fetchTodayReadings()
        await fetchTodaySteps()
        await fetchTodaySleep()
        await fetchTodayMindfulMinutes()
        await fetchTodayActiveMinutes()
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

    /// Estimated active minutes from steps (for display when Exercise Time is unavailable).
    /// Rough heuristic: ~100 steps/minute of walking.
    var estimatedActiveMinutesFromSteps: Int {
        todaySteps / 100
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
        if todaySteps > 0 {
            parts.append("Steps today: \(todaySteps)")
        }
        if todaySleepHours > 0 {
            parts.append("Sleep (HealthKit): \(String(format: "%.1f", todaySleepHours))h")
        }
        if todayActiveMinutes > 0 {
            parts.append("Exercise time: \(todayActiveMinutes) min")
        }
        if todayMindfulMinutes > 0 {
            parts.append("Mindful minutes: \(todayMindfulMinutes)")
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
