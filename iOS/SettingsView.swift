import SwiftUI

struct SettingsView: View {
    @Environment(ProgressStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var notificationsDenied = false
    @State private var confirmingReset = false

    var body: some View {
        let settings = store.settings

        NavigationStack {
            Form {
                Section {
                    Toggle("Daily reminder", systemImage: "bell.badge", isOn: remindersBinding)
                    if settings.remindersEnabled {
                        DatePicker("Remind me at", selection: reminderTimeBinding,
                                   displayedComponents: .hourAndMinute)
                        Toggle("Streak rescue", systemImage: "flame", isOn: streakNudgeBinding)
                    }
                } header: {
                    Text("Reminders")
                } footer: {
                    if notificationsDenied {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Notifications are turned off for Crown Lock.")
                            Button("Open Settings") {
                                if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                                    openURL(url)
                                }
                            }
                            .font(.footnote.bold())
                        }
                    } else {
                        Text("""
                        One reminder a day until you crack the daily lock. Days you've already cracked are \
                        skipped. Streak rescue adds a last call in the evening when a streak would end that \
                        night. Reminders show up on your Apple Watch too.
                        """)
                    }
                }

                Section {
                    Toggle("Sound effects", systemImage: "speaker.wave.2", isOn: soundBinding)
                } header: {
                    Text("Apple Watch")
                } footer: {
                    Text("Ticks and clicks on the watch speaker, on top of the haptics. Off in silent mode.")
                }

                if ProgressStore.iCloudBuildEnabled {
                    storageSection(settings)
                } else {
                    Section {
                        LabeledContent("Save progress to", value: "This iPhone")
                    } header: {
                        Text("Storage")
                    } footer: {
                        Text("""
                        Progress is saved on this iPhone and your Apple Watch. iCloud backup needs a paid Apple \
                        Developer account to switch on.
                        """)
                    }
                }

                Section {
                    LabeledContent("Apple Watch", value: store.isPaired ? "Paired" : "Not paired")
                    Button("Reset progress", systemImage: "trash", role: .destructive) {
                        confirmingReset = true
                    }
                    // Attached to the button so the dialog morphs out of it on iOS 26+.
                    .confirmationDialog("Reset all progress on iPhone and Apple Watch?",
                                        isPresented: $confirmingReset,
                                        titleVisibility: .visible) {
                        Button("Reset", role: .destructive) { store.reset() }
                        Button("Cancel", role: .cancel) {}
                    }
                }
            }
            .navigationTitle("Settings")
            .task {
                // Notice if notifications were switched off in the Settings app.
                if settings.remindersEnabled {
                    notificationsDenied = !(await ReminderScheduler.isAuthorized())
                }
            }
        }
    }

    private func storageSection(_ settings: AppSettings) -> some View {
        Section {
            Picker("Save progress to", selection: storageBinding) {
                ForEach(AppSettings.Storage.allCases, id: \.self) { storage in
                    Text(storage.label).tag(storage)
                }
            }
            if settings.storage == .iCloud && !store.isICloudAvailable {
                Label("Sign in to iCloud in the Settings app to back up your progress.",
                      systemImage: "exclamationmark.icloud")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            }
        } header: {
            Text("Storage")
        } footer: {
            switch settings.storage {
            case .iCloud:
                Text("""
                Progress is saved on this iPhone and backed up to iCloud, so it comes back if you reinstall the \
                app or get a new iPhone.
                """)
            case .device:
                Text("""
                Progress is saved only on this iPhone and your Apple Watch. Deleting the app deletes it. The \
                last iCloud backup is kept but no longer updated.
                """)
            }
        }
    }

    private var remindersBinding: Binding<Bool> {
        Binding {
            store.settings.remindersEnabled
        } set: { isOn in
            guard isOn else {
                notificationsDenied = false
                store.updateSettings { $0.remindersEnabled = false }
                return
            }
            Task {
                let allowed = await ReminderScheduler.requestAuthorization()
                notificationsDenied = !allowed
                if allowed { store.updateSettings { $0.remindersEnabled = true } }
            }
        }
    }

    private var reminderTimeBinding: Binding<Date> {
        Binding {
            let settings = store.settings
            let time = DateComponents(hour: settings.reminderHour, minute: settings.reminderMinute)
            return Calendar.current.date(from: time) ?? .now
        } set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            store.updateSettings {
                $0.reminderHour = parts.hour ?? 19
                $0.reminderMinute = parts.minute ?? 0
            }
        }
    }

    private var streakNudgeBinding: Binding<Bool> {
        Binding {
            store.settings.streakNudgeEnabled
        } set: { isOn in
            store.updateSettings { $0.streakNudgeEnabled = isOn }
        }
    }

    private var soundBinding: Binding<Bool> {
        Binding {
            store.settings.soundEnabled
        } set: { isOn in
            store.updateSettings { $0.soundEnabled = isOn }
        }
    }

    private var storageBinding: Binding<AppSettings.Storage> {
        Binding {
            store.settings.storage
        } set: { storage in
            store.updateSettings { $0.storage = storage }
        }
    }
}

#Preview {
    SettingsView()
        .environment(ProgressStore.shared)
}
