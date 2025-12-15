//
//  ContentView.swift
//  SystemSounds Tester
//
//  Created by Daniel Oxley on 15/12/2025.
//

import SwiftUI
import AudioToolbox
import Combine

// MARK: - Model

/// A lightweight representation of a system sound with a stable ID and human-friendly name.
struct SystemSound: Identifiable {
    let id: SystemSoundID
    let name: String
}

/// Curated catalog of commonly used public SystemSoundIDs.
/// Note: iOS does not expose an API to enumerate all private system sounds.
/// This list includes the public/known IDs that are stable across releases.
/// You can expand this list with additional IDs you discover.
private let systemSoundCatalog: [SystemSound] = [
    // UI sounds (tap/click)
    .init(id: 1104, name: "Tock (Keyboard Tap)"),
    .init(id: 1105, name: "Tock (Keyboard Modifier)"),
    .init(id: 1106, name: "Tock (Spacebar)"),
    .init(id: 1107, name: "Tock (Delete)"),

    // Alerts
    .init(id: 1000, name: "New Mail"),
    .init(id: 1001, name: "Mail Sent"),
    .init(id: 1002, name: "Voicemail"),
    .init(id: 1003, name: "Received Message"),
    .init(id: 1004, name: "Sent Message"),
    .init(id: 1005, name: "Alarm"),
    .init(id: 1006, name: "Low Power"),
    .init(id: 1007, name: "SMS Received 1"),
    .init(id: 1008, name: "SMS Received 2"),
    .init(id: 1009, name: "SMS Received 3"),
    .init(id: 1010, name: "SMS Received 4"),
    .init(id: 1011, name: "SMS Received 5"),
    .init(id: 1012, name: "SMS Received 6"),
    .init(id: 1013, name: "Tweet Sent"),
    .init(id: 1014, name: "Anticipate"),
    .init(id: 1015, name: "Bloom"),
    .init(id: 1016, name: "Calypso"),
    .init(id: 1017, name: "Chime"),
    .init(id: 1018, name: "Chord"),
    .init(id: 1019, name: "Circles"),
    .init(id: 1020, name: "Complete"),
    .init(id: 1021, name: "Hello"),
    .init(id: 1022, name: "Input Click"),
    .init(id: 1023, name: "Keys"),
    .init(id: 1024, name: "Mail Sent (Old)"),
    .init(id: 1025, name: "Minuet"),
    .init(id: 1026, name: "News Flash"),
    .init(id: 1027, name: "Noir"),
    .init(id: 1028, name: "Sherwood Forest"),
    .init(id: 1029, name: "Spell"),
    .init(id: 1030, name: "Suspense"),
    .init(id: 1031, name: "Telegraph"),
    .init(id: 1032, name: "Tiptoes"),
    .init(id: 1033, name: "Typewriters"),
    .init(id: 1034, name: "Tiptoe"),
    .init(id: 1335, name: "Typewriters"),
    .init(id: 1336, name: "Update"),
          
    // Vibrate (special case)
    .init(id: kSystemSoundID_Vibrate, name: "Vibrate"),

    // Misc system
    .init(id: 1054, name: "SMS Received 7"),
    .init(id: 1057, name: "Swoosh"),
    .init(id: 1070, name: "Photo Shutter"),
]

// MARK: - Player

@MainActor
final class SystemSoundPlayer: ObservableObject {
    @Published var currentlyPlaying: SystemSoundID? = nil

    func play(_ sound: SystemSound) {
        currentlyPlaying = sound.id
        // Use completion callback to clear selection after playback.
        AudioServicesPlaySystemSoundWithCompletion(sound.id) { [weak self] in
            Task { @MainActor in
                if self?.currentlyPlaying == sound.id {
                    self?.currentlyPlaying = nil
                }
            }
        }
    }
}

// MARK: - View

struct ContentView: View {
    @StateObject private var player = SystemSoundPlayer()
    @State private var query: String = ""

    private var filteredSounds: [SystemSound] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return systemSoundCatalog }
        return systemSoundCatalog.filter { sound in
            sound.name.localizedCaseInsensitiveContains(q) || "\(sound.id)".contains(q)
        }
    }

    var body: some View {
        NavigationStack {
            List(filteredSounds) { sound in
                Button {
                    player.play(sound)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(sound.name)
                                .font(.body)
                            Text("ID: \(sound.id)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if player.currentlyPlaying == sound.id {
                            ProgressView()
                                .controlSize(.small)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text("Play \(sound.name)"))
            }
            .navigationTitle("System Sounds")
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "Filter by name or ID")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu("Actions") {
                        Button("Play Vibrate") {
                            AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
                        }
                        Button("Stop All") {
                            // There is no explicit stop; this is a no-op placeholder.
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}

