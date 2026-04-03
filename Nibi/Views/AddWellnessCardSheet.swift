import SwiftUI

struct AddWellnessCardSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(CustomCardStore.self) private var store

    var onAdd: (CustomWellnessCard) -> Void

    @State private var showCustomForm = false

    @State private var customTitle = ""
    @State private var customUnit = ""
    @State private var customGoal = 5
    @State private var customStep = 1
    @State private var selectedIcon = CustomWellnessCard.availableIcons[0]
    @State private var selectedColorHex = CustomWellnessCard.availableColors[0].hex

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    catalogSection
                    Divider().padding(.horizontal)
                    customSection
                }
                .padding(.vertical, 16)
            }
            .background(NibiTheme.background)
            .navigationTitle("Add Wellness Block")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    // MARK: - Catalog

    private var catalogSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Add")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(NibiTheme.textPrimary)
                .padding(.horizontal)

            Text("Tap to add a wellness block instantly")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(NibiTheme.textSecondary)
                .padding(.horizontal)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(CustomWellnessCard.catalog) { item in
                    let alreadyAdded = store.hasCard(titled: item.title)
                    Button {
                        guard !alreadyAdded else { return }
                        let card = CustomWellnessCard(
                            id: UUID(),
                            title: item.title,
                            unit: item.unit,
                            goal: item.goal,
                            iconName: item.iconName,
                            colorHex: item.colorHex,
                            step: item.step
                        )
                        onAdd(card)
                        dismiss()
                    } label: {
                        HStack(spacing: 10) {
                            NibiIcon(name: item.iconName, color: item.color, size: 18)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.title)
                                    .font(.system(.subheadline, design: .rounded).bold())
                                    .foregroundStyle(alreadyAdded ? NibiTheme.textSecondary : NibiTheme.textPrimary)
                                Text("\(item.goal) \(item.unit)")
                                    .font(.system(.caption2, design: .rounded))
                                    .foregroundStyle(NibiTheme.textSecondary)
                            }
                            Spacer()
                            if alreadyAdded {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                                    .font(.system(size: 14))
                            }
                        }
                        .padding(12)
                        .background(alreadyAdded ? NibiTheme.surface.opacity(0.5) : NibiTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
                        .shadow(color: NibiTheme.cardShadow, radius: 4, y: 1)
                    }
                    .buttonStyle(.plain)
                    .disabled(alreadyAdded)
                }
            }
            .padding(.horizontal)
        }
    }

    // MARK: - Custom

    private var customSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Create Your Own")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(NibiTheme.textPrimary)
                .padding(.horizontal)

            if !showCustomForm {
                Button {
                    withAnimation(.spring(duration: 0.3)) { showCustomForm = true }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(NibiTheme.primary)
                        Text("Design a custom block")
                            .font(.system(.subheadline, design: .rounded).bold())
                            .foregroundStyle(NibiTheme.primary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(NibiTheme.primary.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
                }
                .buttonStyle(.plain)
                .padding(.horizontal)
            } else {
                customForm
            }
        }
    }

    private var customForm: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Title")
                    .font(.system(.caption, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textSecondary)
                TextField("e.g. Caffeine", text: $customTitle)
                    .textFieldStyle(.plain)
                    .padding(12)
                    .background(NibiTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(NibiTheme.textSecondary.opacity(0.2)))
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Unit")
                    .font(.system(.caption, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textSecondary)
                TextField("e.g. cups, minutes, entries", text: $customUnit)
                    .textFieldStyle(.plain)
                    .padding(12)
                    .background(NibiTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(NibiTheme.textSecondary.opacity(0.2)))
            }

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Goal")
                        .font(.system(.caption, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.textSecondary)
                    Stepper(value: $customGoal, in: 1...100000, step: customStep) {
                        Text("\(customGoal)")
                            .font(.system(.body, design: .rounded).bold())
                            .foregroundStyle(NibiTheme.textPrimary)
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Step")
                        .font(.system(.caption, design: .rounded).bold())
                        .foregroundStyle(NibiTheme.textSecondary)
                    Stepper(value: $customStep, in: 1...1000) {
                        Text("\(customStep)")
                            .font(.system(.body, design: .rounded).bold())
                            .foregroundStyle(NibiTheme.textPrimary)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Icon")
                    .font(.system(.caption, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textSecondary)
                HStack(spacing: 10) {
                    ForEach(CustomWellnessCard.availableIcons, id: \.self) { icon in
                        Button {
                            selectedIcon = icon
                        } label: {
                            NibiIcon(name: icon, color: selectedIcon == icon ? Color(hex: selectedColorHex) : NibiTheme.textSecondary, size: 22)
                                .frame(width: 38, height: 38)
                                .background(selectedIcon == icon ? Color(hex: selectedColorHex).opacity(0.15) : NibiTheme.surface)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(selectedIcon == icon ? Color(hex: selectedColorHex) : NibiTheme.textSecondary.opacity(0.15), lineWidth: 1.5)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Color")
                    .font(.system(.caption, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textSecondary)
                HStack(spacing: 10) {
                    ForEach(CustomWellnessCard.availableColors, id: \.hex) { palette in
                        Button {
                            selectedColorHex = palette.hex
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: palette.hex))
                                    .frame(width: 30, height: 30)
                                if selectedColorHex == palette.hex {
                                    Circle()
                                        .stroke(.white, lineWidth: 2)
                                        .frame(width: 24, height: 24)
                                }
                            }
                            .frame(width: 38, height: 38)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Button {
                let card = CustomWellnessCard(
                    id: UUID(),
                    title: customTitle.trimmingCharacters(in: .whitespacesAndNewlines),
                    unit: customUnit.trimmingCharacters(in: .whitespacesAndNewlines),
                    goal: customGoal,
                    iconName: selectedIcon,
                    colorHex: selectedColorHex,
                    step: customStep
                )
                onAdd(card)
                dismiss()
            } label: {
                Text("Add Block")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        customTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || customUnit.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            ? NibiTheme.textSecondary.opacity(0.4)
                            : NibiTheme.primary
                    )
                    .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerSM, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(customTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || customUnit.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

            previewCard
        }
        .padding(16)
        .background(NibiTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
        .shadow(color: NibiTheme.cardShadow, radius: 6, y: 2)
        .padding(.horizontal)
    }

    @ViewBuilder
    private var previewCard: some View {
        if !customTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text("Preview")
                    .font(.system(.caption2, design: .rounded).bold())
                    .foregroundStyle(NibiTheme.textSecondary)
                WellnessCardView(
                    title: customTitle,
                    value: "0 \(customUnit)",
                    goal: "Goal: \(customGoal) \(customUnit)",
                    progress: 0,
                    color: Color(hex: selectedColorHex),
                    icon: selectedIcon,
                    isEmpty: true
                )
            }
        }
    }
}
