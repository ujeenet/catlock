import CatDetector
import SwiftUI

final class SettingsModel: ObservableObject {
    @Published var rules: CatRules { didSet { if rules != oldValue { error = save(rules) } } }
    @Published var purr: Bool { didSet { setPurr(purr) } }
    @Published private(set) var error: String?

    /// Returns why the rules could not be saved, or nil.
    private let save: (CatRules) -> String?
    private let setPurr: (Bool) -> Void

    init(rules: CatRules, purr: Bool, error: String?,
         save: @escaping (CatRules) -> String?, setPurr: @escaping (Bool) -> Void) {
        self.rules = rules
        self.purr = purr
        self.error = error
        self.save = save
        self.setPurr = setPurr
    }
}

struct SettingsView: View {
    @ObservedObject var model: SettingsModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Lock the keyboard when").font(.headline)
            ForEach(model.rules.keys.indices, id: \.self) { index in
                ruleRow(index)
            }
            Button("Add rule") {
                model.rules.keys.append(CatRules.KeyRule(count: 3, neighbours: false, seconds: 1))
            }

            Divider()
            Text("Trackpad and mouse").font(.headline)
            Toggle("Lock when a click is held without moving", isOn: Binding(
                get: { model.rules.trackpad.seconds > 0 },
                set: { model.rules.trackpad.seconds = $0 ? CatRules.standard.trackpad.seconds : 0 }))
            if model.rules.trackpad.seconds > 0 {
                Stepper("Hold for \(format(model.rules.trackpad.seconds)) s",
                        value: $model.rules.trackpad.seconds, in: 0.5...30, step: 0.5)
                Stepper("Movement allowed: \(format(model.rules.trackpad.movement)) points",
                        value: $model.rules.trackpad.movement, in: 0...100, step: 5)
            }

            Toggle("Lock when something rests on the trackpad without clicking", isOn: Binding(
                get: { model.rules.trackpad.touchSeconds > 0 },
                set: { model.rules.trackpad.touchSeconds = $0 ? 5 : 0 }))
            if model.rules.trackpad.touchSeconds > 0 {
                Stepper("Rest for \(format(model.rules.trackpad.touchSeconds)) s",
                        value: $model.rules.trackpad.touchSeconds, in: 1...60, step: 1)
                Text("Your own resting thumb or palm can set this off.")
                    .font(.caption).foregroundColor(.secondary)
            }

            Divider()
            Toggle("Purr when a cat is detected", isOn: $model.purr)

            if let error = model.error {
                Text("⚠️ \(error)").foregroundColor(.red).fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                Spacer()
                Button("Restore defaults") { model.rules = .standard }
            }
        }
        .padding(20)
        .frame(width: 520)
    }

    private func ruleRow(_ index: Int) -> some View {
        // Guards against SwiftUI reading a row that was just removed.
        let rule = Binding<CatRules.KeyRule>(
            get: { index < model.rules.keys.count ? model.rules.keys[index] : CatRules.standard.keys[0] },
            set: { new in
                guard index < model.rules.keys.count else { return }
                var new = new
                // A single key must be held a while, or every key press would lock.
                if new.count == 1 { new.seconds = max(new.seconds, 1) }
                model.rules.keys[index] = new
            })
        return HStack(spacing: 10) {
            Stepper("\(rule.wrappedValue.count) \(rule.wrappedValue.count == 1 ? "key" : "keys")",
                    value: rule.count, in: 1...10)
                .frame(width: 85, alignment: .leading)
            Picker("", selection: rule.neighbours) {
                Text("anywhere").tag(false)
                Text("touching").tag(true)
            }
            .labelsHidden()
            .frame(width: 110)
            Stepper(rule.wrappedValue.seconds == 0 ? "immediately" : "held \(format(rule.wrappedValue.seconds)) s",
                    value: rule.seconds, in: (rule.wrappedValue.count == 1 ? 1 : 0)...30, step: 0.25)
                .frame(width: 140, alignment: .leading)
            Spacer()
            Button { model.rules.keys.remove(at: index) } label: { Image(systemName: "trash") }
                .help("Remove rule")
        }
    }

    private func format(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...2)))
    }
}
