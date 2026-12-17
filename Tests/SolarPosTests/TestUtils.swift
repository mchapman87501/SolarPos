// Copyright © 2026 Mitch Chapman.  All rights reserved.

func approx(_ actual: Double, _ expected: Double, epsilon: Double = 1.0e-5) -> Bool {
    let nonZero = abs(expected) >= 1.0e-6
    let fractError = (nonZero ? (abs((actual - expected) / expected)) : abs(actual - expected))
    return fractError <= epsilon
}
