//
//  SettingsView.swift
//  FocusShift
//
//  Created by lucazade on 16/03/2026.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel: SettingsViewModel
    
    init(useCase: ConfigureKeybindingsUseCase) {
        _viewModel = StateObject(wrappedValue: SettingsViewModel(useCase: useCase))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0){
            // Header
            HStack {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text("FocusShift")
                        .font(.headline)
                    Text("Hyprland-style window focus switching")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding()
            
            Divider()
            
            VStack(spacing: 0){
                ForEach(KeybindingAction.allCases, id: \.self) { action in
                    KeybindingRow(
                        action: action,
                        keybinding: viewModel.mappings[action],
                        isListening: viewModel.listeningFor == action,
                        onTap: { viewModel.listening(for: action) },
                        onNewKeybinding: {viewModel.assign($0, to: action)},
                        onCancel: { viewModel.cancelListening() }
                    )
                    
                    if action != KeybindingAction.allCases.last {
                        Divider()
                            .padding(.leading)
                    }
                }
            }
            
            Divider()
            
            // Footer
            HStack {
                Button("Reset to Defaults") {
                    viewModel.resetToDefaults()
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .font(.caption)

                Spacer()

                Text("Changes apply immediately")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding()
        }
        .frame(width: 380)
        .background(.windowBackground)
        
    }
}

struct KeybindingRow: View {

    let action: KeybindingAction
    let keybinding: Keybinding?
    let isListening: Bool
    let onTap: () -> Void
    let onNewKeybinding: (Keybinding) -> Void
    let onCancel: () -> Void

    var body: some View {
        HStack {
            // Direction icon
            Image(systemName: iconName)
                .frame(width: 20)
                .foregroundStyle(.secondary)

            // Action label
            Text(action.displayName)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Keybinding badge / recording state
            if isListening {
                RecordingBadge(
                    onNewKeybinding: onNewKeybinding,
                    onCancel: onCancel
                )
            } else {
                KeybindingBadge(keybinding: keybinding)
                    .onTapGesture { onTap() }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }

    private var iconName: String {
        switch action {
        case .focusLeft:  return "arrow.left"
        case .focusRight: return "arrow.right"
        case .focusUp:    return "arrow.up"
        case .focusDown:  return "arrow.down"
        case .raiseLeft:  return "arrow.left.to.line"
        case .raiseRight: return "arrow.right.to.line"
        case .raiseUp:    return "arrow.up.to.line"
        case .raiseDown:  return "arrow.down.to.line"
        }
    }
}

// MARK: - KeybindingBadge

struct KeybindingBadge: View {

    let keybinding: Keybinding?

    var body: some View {
        Text(keybinding?.display ?? "–")
            .font(.system(.body, design: .monospaced))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(.quaternary)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .foregroundStyle(keybinding == nil ? .tertiary : .primary)
    }
}

// MARK: - RecordingBadge

/// Captures the next keypress and reports it as a new Keybinding.
/// Uses NSEvent local monitor — safe here because Settings window is focused.
struct RecordingBadge: View {

    let onNewKeybinding: (Keybinding) -> Void
    let onCancel: () -> Void

    @State private var monitor: Any?

    var body: some View {
        Text("Press keys...")
            .font(.system(.body, design: .monospaced))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(.blue.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .foregroundStyle(.blue)
            .onAppear { startMonitoring() }
            .onDisappear { stopMonitoring() }
    }

    private func startMonitoring() {
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if event.keyCode == 53 {
                // Escape — cancel recording
                onCancel()
                return nil
            }

            // Convert NSEvent modifiers to Carbon modifier flags
            let carbonModifiers = carbonFlags(from: event.modifierFlags)

            let keybinding = Keybinding(
                keyCode: UInt32(event.keyCode),
                modifierFlags: carbonModifiers
            )

            onNewKeybinding(keybinding)
            return nil // consume the event
        }
    }

    private func stopMonitoring() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
        }
        monitor = nil
    }

    /// Converts NSEvent.ModifierFlags to Carbon modifier flag bitmask
    private func carbonFlags(from flags: NSEvent.ModifierFlags) -> UInt32 {
        var carbonFlags: UInt32 = 0
        if flags.contains(.command) { carbonFlags |= 256  }  // cmdKey
        if flags.contains(.option)  { carbonFlags |= 2048 }  // optionKey
        if flags.contains(.control) { carbonFlags |= 4096 }  // controlKey
        if flags.contains(.shift)   { carbonFlags |= 512  }  // shiftKey
        return carbonFlags
    }
}
