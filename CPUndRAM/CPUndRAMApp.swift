//
//  CPUndRAMApp.swift
//  CPUndRAM
//
//  Created by Anıl Aygün on 2.10.2025.
//

import SwiftUI

@main
struct CPUndRAMApp: App {
    @StateObject private var monitor = SystemMonitor()

    var body: some Scene {
        MenuBarExtra {
            ContentView()
                .environmentObject(monitor)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "cpu")
                Text(monitor.cpuUsage, format: .percent.precision(.fractionLength(0)))
            }
        }
        .menuBarExtraStyle(.window)
    }
}
