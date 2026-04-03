import SwiftUI

struct MyRoutineView: View {
    @Environment(RoutineStore.self) private var store
    @State private var expanded = UserDefaults.standard.object(forKey: "nibi_routine_expanded") == nil
        ? true : UserDefaults.standard.bool(forKey: "nibi_routine_expanded")
    @State private var showEditSheet = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            if expanded {
                todayFitness
                supplementChecklist
            }
        }
        .animation(.spring(duration: 0.3), value: expanded)
        .sheet(isPresented: $showEditSheet) {
            EditRoutineSheet()
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Button {
                withAnimation(.spring(duration: 0.3)) {
                    expanded.toggle()
                    UserDefaults.standard.set(expanded, forKey: "nibi_routine_expanded")
                }
            } label: {
                HStack(spacing: 6) {
                    Text("My Routine")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(NibiTheme.textPrimary)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(NibiTheme.textSecondary)
                        .rotationEffect(.degrees(expanded ? 0 : -90))
                }
            }
            .buttonStyle(.plain)

            Spacer()

            if expanded {
                Button {
                    showEditSheet = true
                } label: {
                    Text("Edit")
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.primary)
                }
            }
        }
    }

    // MARK: - Today's Fitness

    private var todayFitness: some View {
        VStack(alignment: .leading, spacing: 8) {
            let classes = store.todayClasses
            if classes.isEmpty {
                restDayCard
            } else {
                ForEach(classes) { item in
                    fitnessRow(item)
                }
            }

            if store.weekSchedule.count > (store.todayClasses.isEmpty ? 0 : 1) {
                weekPreview
            }
        }
    }

    private func fitnessRow(_ item: FitnessClass) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(item.color.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: item.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(item.color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.system(.subheadline, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)
                Text("\(item.location) · \(item.time)")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(NibiTheme.textSecondary)
            }

            Spacer()

            Text("Today")
                .font(.system(.caption2, design: .rounded).bold())
                .foregroundStyle(NibiTheme.primary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(NibiTheme.primary.opacity(0.1))
                .clipShape(Capsule())
        }
        .padding(12)
        .background(item.color.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
    }

    private var restDayCard: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(NibiTheme.accent.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: "leaf.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(NibiTheme.accent)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Rest Day")
                    .font(.system(.subheadline, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textPrimary)
                Text("No classes today — enjoy recovery!")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(NibiTheme.textSecondary)
            }

            Spacer()
        }
        .padding(12)
        .background(NibiTheme.accent.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
    }

    private var weekPreview: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("This Week")
                .font(.system(.caption, design: .rounded).bold())
                .foregroundStyle(NibiTheme.textSecondary)
                .padding(.top, 4)

            let todayWeekday = Weekday.fromCalendar(Calendar.current.component(.weekday, from: Date()))
            ForEach(store.weekSchedule, id: \.0) { day, classes in
                if day != todayWeekday {
                    HStack(spacing: 8) {
                        Text(day.short)
                            .font(.system(.caption, design: .rounded).bold())
                            .foregroundStyle(NibiTheme.textSecondary)
                            .frame(width: 32, alignment: .leading)

                        ForEach(classes) { cls in
                            HStack(spacing: 4) {
                                Image(systemName: cls.icon)
                                    .font(.system(size: 10))
                                    .foregroundStyle(cls.color)
                                Text(cls.name)
                                    .font(.system(.caption2, design: .rounded))
                                    .foregroundStyle(NibiTheme.textPrimary)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(cls.color.opacity(0.08))
                            .clipShape(Capsule())
                        }

                        Spacer()
                    }
                }
            }
        }
        .padding(12)
        .background(NibiTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
        .shadow(color: NibiTheme.cardShadow, radius: 6, x: 0, y: 2)
    }

    // MARK: - Supplement Checklist

    private var supplementChecklist: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Daily Supplements")
                    .font(.system(.caption, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textSecondary)

                Spacer()

                let checked = store.checkedSupplements.count
                let total = store.supplements.count
                if total > 0 {
                    Text("\(checked)/\(total)")
                        .font(.system(.caption2, design: .rounded).bold())
                        .foregroundStyle(checked == total ? NibiTheme.accent : NibiTheme.textSecondary)
                }
            }

            if store.supplements.isEmpty {
                Text("Tap Edit to add supplements")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(NibiTheme.textSecondary)
                    .padding(.vertical, 8)
            } else {
                supplementProgressBar

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(store.supplements) { item in
                        supplementTile(item)
                    }
                }
            }
        }
        .padding(12)
        .background(NibiTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
        .shadow(color: NibiTheme.cardShadow, radius: 6, x: 0, y: 2)
    }

    private var supplementProgressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(NibiTheme.accent.opacity(0.12))
                    .frame(height: 4)
                Capsule()
                    .fill(NibiTheme.accent)
                    .frame(width: max(4, geo.size.width * store.supplementProgress), height: 4)
                    .animation(.easeOut(duration: 0.4), value: store.supplementProgress)
            }
        }
        .frame(height: 4)
    }

    private func supplementTile(_ item: SupplementItem) -> some View {
        let checked = store.isChecked(item.id)
        return Button {
            withAnimation(.spring(duration: 0.25)) {
                store.toggleSupplement(item.id)
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: checked ? "checkmark.circle.fill" : item.icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(checked ? NibiTheme.accent : item.color)
                    .contentTransition(.symbolEffect(.replace))

                Text(item.name)
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(checked ? NibiTheme.textSecondary : NibiTheme.textPrimary)
                    .strikethrough(checked, color: NibiTheme.textSecondary.opacity(0.5))
                    .lineLimit(1)

                Spacer()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(checked ? NibiTheme.accent.opacity(0.06) : item.color.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: checked)
    }
}

// MARK: - Edit Routine Sheet

struct EditRoutineSheet: View {
    @Environment(RoutineStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var tab = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("", selection: $tab) {
                    Text("Fitness").tag(0)
                    Text("Supplements").tag(1)
                }
                .pickerStyle(.segmented)
                .padding()

                if tab == 0 {
                    fitnessEditor
                } else {
                    supplementEditor
                }
            }
            .navigationTitle("Edit Routine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(.body, design: .rounded).bold())
                }
            }
        }
    }

    // MARK: - Fitness Editor

    @State private var newClassName = ""
    @State private var newClassLocation = ""
    @State private var newClassDay: Weekday = .monday
    @State private var newClassTime = "7:00 PM"
    @State private var selectedPresetIndex = 0
    @State private var showAddClass = false

    private var fitnessEditor: some View {
        List {
            Section("Your Classes") {
                if store.fitnessClasses.isEmpty {
                    Text("No classes yet")
                        .foregroundStyle(NibiTheme.textSecondary)
                } else {
                    ForEach(store.fitnessClasses) { cls in
                        HStack(spacing: 12) {
                            Image(systemName: cls.icon)
                                .foregroundStyle(cls.color)
                                .frame(width: 24)
                            VStack(alignment: .leading) {
                                Text(cls.name)
                                    .font(.system(.subheadline, design: .rounded).bold())
                                Text("\(cls.day.full) · \(cls.time) · \(cls.location)")
                                    .font(.caption)
                                    .foregroundStyle(NibiTheme.textSecondary)
                            }
                        }
                    }
                    .onDelete { indexSet in
                        let ids = indexSet.map { store.fitnessClasses[$0].id }
                        ids.forEach { store.removeClass($0) }
                    }
                }
            }

            Section("Add Class") {
                Picker("Template", selection: $selectedPresetIndex) {
                    ForEach(Array(FitnessClass.presets.enumerated()), id: \.offset) { i, p in
                        Label(p.name, systemImage: p.icon).tag(i)
                    }
                }

                TextField("Location", text: $newClassLocation)
                    .font(.system(.body, design: .rounded))

                Picker("Day", selection: $newClassDay) {
                    ForEach(Weekday.allCases.sorted()) { day in
                        Text(day.full).tag(day)
                    }
                }

                TextField("Time (e.g. 7:00 PM)", text: $newClassTime)
                    .font(.system(.body, design: .rounded))

                Button {
                    let preset = FitnessClass.presets[selectedPresetIndex]
                    let cls = FitnessClass(
                        name: preset.name,
                        location: newClassLocation.isEmpty ? "Studio" : newClassLocation,
                        day: newClassDay,
                        time: newClassTime.isEmpty ? "7:00 PM" : newClassTime,
                        icon: preset.icon,
                        colorHex: preset.colorHex
                    )
                    store.addClass(cls)
                    newClassLocation = ""
                    newClassTime = "7:00 PM"
                } label: {
                    Label("Add to Schedule", systemImage: "plus.circle.fill")
                        .font(.system(.body, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.primary)
                }
            }
        }
    }

    // MARK: - Supplement Editor

    @State private var selectedSupPresetIndex = 0

    private var supplementEditor: some View {
        List {
            Section("Your Supplements") {
                if store.supplements.isEmpty {
                    Text("No supplements yet")
                        .foregroundStyle(NibiTheme.textSecondary)
                } else {
                    ForEach(store.supplements) { sup in
                        HStack(spacing: 12) {
                            Image(systemName: sup.icon)
                                .foregroundStyle(sup.color)
                                .frame(width: 24)
                            Text(sup.name)
                                .font(.system(.subheadline, design: .rounded))
                        }
                    }
                    .onDelete { indexSet in
                        let ids = indexSet.map { store.supplements[$0].id }
                        ids.forEach { store.removeSupplement($0) }
                    }
                }
            }

            Section("Add Supplement") {
                Picker("Template", selection: $selectedSupPresetIndex) {
                    ForEach(Array(SupplementItem.presets.enumerated()), id: \.offset) { i, p in
                        Label(p.name, systemImage: p.icon).tag(i)
                    }
                }

                Button {
                    let preset = SupplementItem.presets[selectedSupPresetIndex]
                    let sup = SupplementItem(
                        name: preset.name,
                        icon: preset.icon,
                        colorHex: preset.colorHex
                    )
                    store.addSupplement(sup)
                } label: {
                    Label("Add Supplement", systemImage: "plus.circle.fill")
                        .font(.system(.body, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.primary)
                }
            }
        }
    }
}
