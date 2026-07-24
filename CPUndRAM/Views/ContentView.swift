//
//  ContentView.swift
//  CPUndRAM
//
//  Created by Anıl Aygün on 2.10.2025.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var monitor: SystemMonitor

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("System Usage")
                .font(.headline)

            UsageRow(
                icon: "cpu",
                tint: .blue,
                title: "CPU",
                valueText: monitor.cpuUsage.formatted(.percent.precision(.fractionLength(0))),
                progress: monitor.cpuUsage
            )

            UsageRow(
                icon: "memorychip",
                tint: .purple,
                title: "Memory",
                valueText: "\(monitor.memoryUsedGB.formatted(.number.precision(.fractionLength(1)))) / \(monitor.memoryTotalGB.formatted(.number.precision(.fractionLength(0)))) GB",
                progress: monitor.memoryUsage
            )

            Divider()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
        .padding(16)
        .frame(width: 240)
    }
}

private struct UsageRow: View {
    let icon: String
    let tint: Color
    let title: String
    let valueText: String
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label(title, systemImage: icon)
                    .foregroundStyle(tint)
                Spacer()
                Text(valueText)
                    .fontWeight(.semibold)
                    .monospacedDigit()
            }
            ProgressView(value: progress)
                .tint(tint)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(SystemMonitor())
}
