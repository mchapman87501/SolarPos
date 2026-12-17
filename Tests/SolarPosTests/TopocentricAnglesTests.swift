// Copyright © 2026 Mitch Chapman.  All rights reserved.

import Testing
@testable import SolarPos

struct TopocentricAnglesTests {
    @Test func getSurfaceIncidenceAngle() throws {
        // Is this *really* the easiest way to get the parameters
        // needed to create a TopocentricAngles calculator?
        // This is mostly from AppendixA5Tests, and from SolarPos.init.
        let timespec = TimeSpec(year: 2026, month: 12, day: 17, hour: 8, minute: 21, second: 00, gmtOffset:-7)
        let julian = try JulianDay(timespec: timespec)

        let observerLoc = Location(lat: 39.742476, lon: -105.1785, elev: 1830.14)
        let pressure = 820.0 // mbar
        let temperature = 11.0 // Celsius

        let helioPos = HelioPosition(jme: julian.jme)
        let geoPos = GeocentricPosition(helioPos)
        let nutation = Nutations(jce: julian.jce)
        let obliq = ObliquityOfEcliptic(jme: julian.jme, nutations: nutation)
        let apparentSunLon = apparentSunLongitude(
            lon: geoPos.longitude, nl: nutation.longitude,
            r: helioPos.radius)

        let geoSunAngles = GeocentricSunAngles(
            apparentSunLongitude: apparentSunLon,
            meanObliquity: obliq.trueObliq,
            geocentricLatitude: geoPos.latitude)
        
        let apparentSiderealTime = apparentSiderealTime(
            jd: julian.julianDay, jc: julian.jc, nl: nutation.longitude,
            trueObliq: obliq.trueObliq)


        let calculator = TopocentricAngles(apparentSiderealTime: apparentSiderealTime, observerLocation: observerLoc, geoSunAngles: geoSunAngles, earthRadiusVector: helioPos.radius, temperature: temperature, pressure: pressure)
        let panel = Orientation(tilt: 20.0, azimuth: 0.0)
        let expected = 67.948344
        let actual = calculator.getSurfaceIncidenceAngle(panel: panel)
        #expect(approx(actual, expected), "\(actual) != \(expected)")
    }
}
