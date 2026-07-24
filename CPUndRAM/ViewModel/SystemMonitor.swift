//
//  SystemMonitor.swift
//  CPUndRAM
//
//  Created by Anıl Aygün on 2.10.2025.
//

import Foundation
import Darwin

/// Polls host-wide CPU and memory stats via Mach APIs and publishes them for the UI.
@MainActor
final class SystemMonitor: ObservableObject {
    @Published private(set) var cpuUsage: Double = 0        // 0...1
    @Published private(set) var memoryUsedGB: Double = 0
    @Published private(set) var memoryTotalGB: Double = 0
    @Published private(set) var memoryUsage: Double = 0     // 0...1

    private var timer: Timer?
    private var previousCPUTicks: (user: UInt32, system: UInt32, idle: UInt32, nice: UInt32)?
    private let totalMemoryBytes = Double(ProcessInfo.processInfo.physicalMemory)

    init() {
        memoryTotalGB = totalMemoryBytes / 1_073_741_824
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
    }

    deinit {
        timer?.invalidate()
    }

    private func refresh() {
        if let usage = Self.readCPUUsage(previous: &previousCPUTicks) {
            cpuUsage = usage
        }
        if let (used, usage) = Self.readMemoryUsage(totalBytes: totalMemoryBytes) {
            memoryUsedGB = used / 1_073_741_824
            memoryUsage = usage
        }
    }

    /// host_processor_info gives cumulative tick counts since boot, so usage is the delta between two samples.
    private static func readCPUUsage(previous: inout (user: UInt32, system: UInt32, idle: UInt32, nice: UInt32)?) -> Double? {
        var cpuCount: natural_t = 0
        var infoArray: processor_info_array_t!
        var infoCount: mach_msg_type_number_t = 0

        let result = host_processor_info(mach_host_self(), PROCESSOR_CPU_LOAD_INFO, &cpuCount, &infoArray, &infoCount)
        guard result == KERN_SUCCESS, let infoArray else { return nil }
        defer {
            vm_deallocate(mach_task_self_, vm_address_t(bitPattern: infoArray), vm_size_t(Int(infoCount) * MemoryLayout<integer_t>.stride))
        }

        var user: UInt32 = 0, system: UInt32 = 0, idle: UInt32 = 0, nice: UInt32 = 0
        for cpu in 0..<Int(cpuCount) {
            let base = cpu * Int(CPU_STATE_MAX)
            user += UInt32(infoArray[base + Int(CPU_STATE_USER)])
            system += UInt32(infoArray[base + Int(CPU_STATE_SYSTEM)])
            idle += UInt32(infoArray[base + Int(CPU_STATE_IDLE)])
            nice += UInt32(infoArray[base + Int(CPU_STATE_NICE)])
        }

        defer { previous = (user, system, idle, nice) }
        guard let prev = previous else { return nil }

        let userDelta = Double(user &- prev.user)
        let systemDelta = Double(system &- prev.system)
        let idleDelta = Double(idle &- prev.idle)
        let niceDelta = Double(nice &- prev.nice)
        let total = userDelta + systemDelta + idleDelta + niceDelta
        guard total > 0 else { return nil }

        return (userDelta + systemDelta + niceDelta) / total
    }

    private static func readMemoryUsage(totalBytes: Double) -> (usedBytes: Double, usage: Double)? {
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.stride / MemoryLayout<integer_t>.stride)
        let result = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return nil }

        let pageSize = Double(vm_kernel_page_size)
        let used = Double(stats.active_count + stats.wire_count + stats.compressor_page_count) * pageSize
        return (used, totalBytes > 0 ? used / totalBytes : 0)
    }
}
