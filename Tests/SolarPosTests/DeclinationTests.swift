// NOTE: Expected values were obtained from 
// https://www.esrl.noaa.gov/gmd/grad/solcalc/

import Foundation
import Testing

@testable import SolarPos


struct DeclinationTests {
    struct TestRec {
        let year: Int
        let month: UInt
        let day: UInt
        let dst: Bool

        let expected: Double

        init(_ year: Int, _ month: UInt, _ day: UInt, _ dst: Bool, expected: Double) {
            self.year = year
            self.month = month
            self.day = day
            self.dst = dst
            self.expected = expected
        }

        var timespec: TimeSpec {
            TimeSpec(year: year, month: month, day: day, hour: 12, minute: 0, second: 0, gmtOffset: dst ? -6 : -7)
        }

        // NOAA declinations are to the nearest 0.01 degree
        func rounded(_ value: Double) -> Double {
            round(value * 100.0) / 100.0
        }

        func approx(_ actual: Double) -> Bool {
            rounded(actual) == rounded(expected)
        }
    }

    // NOTE: These expected results are from an NOAA site,
    // whose URL I have misplaced,
    // for declination of Santa Fe Municipal airport (KSAF)
    // at local noon on the given dates.
    @Test("declination calculations",
          arguments: [
            TestRec(2004, 7, 1, true, expected: 23.05),
            TestRec(2018, 2, 24, false, expected: -9.27),
            TestRec(2020, 9, 15, true, expected: 2.64)
          ])
    func declinations(_ subTest: TestRec) throws {
        // XXX FIX THIS move declaration to a shared location.
        // Santa Fe Municipal Airport, Santa Fe, NM, USA
        let location = Location(lat: 35.6171111, lon: -106.0894167, elev: 1935.1)

        let temp = 10.0 // degrees C
        let press = 29.92 * 1000.0 / 29.53  // inches Hg, converted to millibar

        let pos = try SolarPos(
            location: location, timespec: subTest.timespec,
            temperature: temp, pressure: press)
        let actual = pos.topoAngles.declination
        #expect(subTest.approx(actual))
    }
}
