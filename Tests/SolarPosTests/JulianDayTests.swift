import Testing

@testable import SolarPos


struct JulianDayTests {
    struct TestRec {
        let year: Int
        let month: UInt
        let day: Double  // Fract. day of month, e.g., 10.5 for noon on the tenth

        let expected: Double

        init(_ year: Int, _ month: UInt, _ day: Double, expected: Double) {
            self.year = year
            self.month = month
            self.day = day
            self.expected = expected
        }
    }

    // Run all of the tests from Table A4.1. of
    // https://docs.nlr.gov/docs/fy08osti/34302.pdf
    // NOTE: These tests appear to be derived from the examples on page 62
    // of Astronomical Algorithms, 2nd Edition, by Jean Meeus.
    @Test(
        "From Table A.4.1",
        arguments: [
            TestRec(2000, 1, 1.5, expected: 2451545.0),
            TestRec(1999, 1, 1.0, expected: 2451179.5),
            TestRec(1987, 1, 27.0, expected: 2446822.5),
            TestRec(1987, 6, 19.5, expected: 2446966.0),
            TestRec(1988, 1, 27.0, expected: 2447187.5),
            TestRec(1988, 6, 19.5, expected: 2447332.0),
            TestRec(1900, 1, 1.0, expected: 2415020.5),
            TestRec(1600, 1, 1.0, expected: 2305447.5),
            TestRec(1600, 12, 31.0, expected: 2305812.5),
            TestRec(837, 4, 10.3, expected: 2026871.8),
            TestRec(-123, 12, 31.0, expected: 1676496.5),
            TestRec(-122, 1, 1.0, expected: 1676497.5),
            TestRec(-1000, 7, 12.5, expected: 1356001.0),
            TestRec(-1000, 2, 29.0, expected: 1355866.5),
            TestRec(-1001, 8, 17.9, expected: 1355671.4),
            TestRec(-4712, 1, 1.5, expected: 0.0),
            // My tests - notice the convenient omission of any tests for
            // dates between 1582/10/05 and 1582/10/14, inclusive.
            TestRec(1582, 10, 15.0, expected: 2299160.5),
        ]
    )
    func fromTableA41(testCase: TestRec) throws {
        do {
            let jday = try JulianDay(
                year: testCase.year, month: testCase.month, day: testCase.day)
            #expect(
                jday.julianDay == testCase.expected,
                "Failed for \(testCase.year), \(testCase.month), \(testCase.day)")
        } catch {
            Issue.record("ERROR for \(testCase.year), \(testCase.month), \(testCase.day): \(error)")
        }
    }

    @Test func getDayNum() throws {
        // From NREL's stest00.c:
        let julian = try JulianDay(year: 1999, month: 7, day: 22.0)
        let daynum = try julian.getDayNum()
        #expect(daynum == 203)
    }

    @Test func julianDayBadMonth() throws {
        #expect(throws: JulianDay.JulianDayError.invalidMonth) {
            try JulianDay(year: 2026, month: 13, day: 15.5)
        }
        #expect(throws: JulianDay.JulianDayError.invalidMonth) {
            try JulianDay(year: 2026, month: 0, day: 15.5)
        }
    }

    @Test func julianDayBadInitParams() throws {
        #expect(throws: JulianDay.JulianDayError.invalidYear) {
            try JulianDay(year: -5000, month: 1, day: 1)
        }

        #expect(throws: JulianDay.JulianDayError.invalidMonth) {
            try JulianDay(year: 2026, month: 0, day: 1)
        }

        #expect(throws: JulianDay.JulianDayError.invalidMonth) {
            try JulianDay(year: 2026, month: 13, day: 1)
        }

        #expect(throws: JulianDay.JulianDayError.invalidDay) {
            try JulianDay(year: 999, month: 2, day: 29)
        }

        #expect(throws: JulianDay.JulianDayError.invalidDay) {
            try JulianDay(year: 2026, month: 12, day: 32.01)
        }
    }
}
