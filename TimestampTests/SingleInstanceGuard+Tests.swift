//
//  SingleInstanceGuard+Tests.swift
//  Timestamp
//
//  Created by Brendan Chen on 2026.12.07.
//

import Testing
@testable import Timestamp

@MainActor
struct SingleInstanceGuardTests {
    @Test("keeps running when no other instances are visible")
    func keepsRunningWhenNoOtherInstancesAreVisible() {
        #expect(SingleInstanceGuard.instanceToYieldTo(myPID: 100, runningPIDs: []) == nil)
    }

    @Test("keeps running when only this instance is visible")
    func keepsRunningWhenOnlyOwnInstanceIsVisible() {
        #expect(SingleInstanceGuard.instanceToYieldTo(myPID: 100, runningPIDs: [100]) == nil)
    }

    @Test("keeps running when the other instance has a higher PID")
    func keepsRunningWhenOtherInstanceHasHigherPID() {
        #expect(SingleInstanceGuard.instanceToYieldTo(myPID: 100, runningPIDs: [100, 200]) == nil)
    }

    @Test("yields to the other instance when it has a lower PID")
    func yieldsToOtherInstanceWithLowerPID() {
        #expect(SingleInstanceGuard.instanceToYieldTo(myPID: 200, runningPIDs: [100]) == 100)
    }

    @Test("yields to the lowest PID when several instances are running")
    func yieldsToLowestPIDWhenSeveralInstancesAreRunning() {
        #expect(SingleInstanceGuard.instanceToYieldTo(myPID: 300, runningPIDs: [100, 200]) == 100)
    }
}
