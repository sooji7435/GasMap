//
//  CoordinateConverter.swift
//  GasMap
//
//  Created by 박윤수 on 4/23/26.
//

import Foundation
import CoreLocation

/// 오피넷 좌표(KATEC)와 GPS 좌표(WGS84)를 서로 변환합니다.
///
/// 두 좌표는 기준이 되는 지구 모양과 중심이 다르기 때문에 두 단계를 거칩니다.
/// - 핀 표시: KATEC → (투영 해제) → Bessel 위경도 → (데이텀 변환) → WGS84 위경도
/// - 주변 조회: WGS84 위경도 → (데이텀 변환) → Bessel 위경도 → (투영) → KATEC
enum CoordinateConverter {

    // MARK: - 공개 함수

    /// 오피넷 좌표 → GPS 좌표
    static func katecToWGS84(x: Double, y: Double) -> CLLocationCoordinate2D {
        let bessel = unproject(x: x, y: y)
        let wgs84 = besselToWGS84(bessel)
        return CLLocationCoordinate2D(latitude: wgs84.lat * 180 / .pi, longitude: wgs84.lon * 180 / .pi)
    }

    /// GPS 좌표 → 오피넷 좌표
    static func convertWGS84ToKATEC(lat: Double, lon: Double) -> (x: Double, y: Double) {
        let wgs84 = Geodetic(lat: lat * .pi / 180, lon: lon * .pi / 180)
        let bessel = wgs84ToBessel(wgs84)
        return project(bessel)
    }

    // MARK: - 기준값

    /// 지구 모양(타원체)
    private struct Ellipsoid {
        let a: Double   // 적도 반지름(m)
        let f: Double   // 납작한 정도
        var e2: Double { f * (2 - f) }

        static let bessel = Ellipsoid(a: 6377397.155, f: 1 / 299.1528128)
        static let wgs84 = Ellipsoid(a: 6378137.0, f: 1 / 298.257223563)
    }

    /// KATEC 투영: 원점 북위 38°·동경 128°, 원점 좌표 (400000, 600000), 축척 0.9999
    private enum Katec {
        static let k0 = 0.9999
        static let lat0 = 38.0 * Double.pi / 180
        static let lon0 = 128.0 * Double.pi / 180
        static let x0 = 400000.0
        static let y0 = 600000.0
    }

    /// Bessel → WGS84 데이텀 변환값 (이동 m, 회전 rad, 축척)
    private enum Datum {
        static let arcsec = Double.pi / 180 / 3600
        static let dx = -115.80, dy = 474.99, dz = 674.11
        static let rx = 1.16 * arcsec, ry = -2.31 * arcsec, rz = -1.63 * arcsec
        static let scale = 1 + 6.43e-6
    }

    /// 위경도(라디안)
    private struct Geodetic {
        let lat: Double
        let lon: Double
    }

    /// 지구 중심을 원점으로 하는 3차원 좌표(m)
    private struct Cartesian {
        let x: Double
        let y: Double
        let z: Double
    }

    // MARK: - 데이텀 변환

    private static func besselToWGS84(_ point: Geodetic) -> Geodetic {
        let p = toCartesian(point, .bessel)
        let moved = Cartesian(
            x: Datum.dx + Datum.scale * (p.x - Datum.rz * p.y + Datum.ry * p.z),
            y: Datum.dy + Datum.scale * (Datum.rz * p.x + p.y - Datum.rx * p.z),
            z: Datum.dz + Datum.scale * (-Datum.ry * p.x + Datum.rx * p.y + p.z)
        )
        return toGeodetic(moved, .wgs84)
    }

    private static func wgs84ToBessel(_ point: Geodetic) -> Geodetic {
        let p = toCartesian(point, .wgs84)
        let x = (p.x - Datum.dx) / Datum.scale
        let y = (p.y - Datum.dy) / Datum.scale
        let z = (p.z - Datum.dz) / Datum.scale
        let moved = Cartesian(
            x: x + Datum.rz * y - Datum.ry * z,
            y: -Datum.rz * x + y + Datum.rx * z,
            z: Datum.ry * x - Datum.rx * y + z
        )
        return toGeodetic(moved, .bessel)
    }

    private static func toCartesian(_ point: Geodetic, _ ellipsoid: Ellipsoid) -> Cartesian {
        let e2 = ellipsoid.e2
        let n = ellipsoid.a / sqrt(1 - e2 * sin(point.lat) * sin(point.lat))
        return Cartesian(
            x: n * cos(point.lat) * cos(point.lon),
            y: n * cos(point.lat) * sin(point.lon),
            z: n * (1 - e2) * sin(point.lat)
        )
    }

    private static func toGeodetic(_ point: Cartesian, _ ellipsoid: Ellipsoid) -> Geodetic {
        let e2 = ellipsoid.e2
        let p = hypot(point.x, point.y)
        // 위도는 한 번에 구할 수 없어서 반복 계산으로 정답에 가까워지게 합니다.
        var lat = atan2(point.z, p * (1 - e2))
        for _ in 0..<5 {
            let n = ellipsoid.a / sqrt(1 - e2 * sin(lat) * sin(lat))
            lat = atan2(point.z + e2 * n * sin(lat), p)
        }
        return Geodetic(lat: lat, lon: atan2(point.y, point.x))
    }

    // MARK: - 투영 (위경도 ↔ 평면 좌표)

    /// 적도에서 해당 위도까지의 자오선 길이(m)
    private static func meridianArc(_ lat: Double) -> Double {
        let e2 = Ellipsoid.bessel.e2
        let e4 = e2 * e2
        let term0: Double = (1 - e2 / 4 - 3 * e4 / 64) * lat
        let term2: Double = (3 * e2 / 8 + 3 * e4 / 32) * sin(2 * lat)
        let term4: Double = (15 * e4 / 256) * sin(4 * lat)
        return Ellipsoid.bessel.a * (term0 - term2 + term4)
    }

    /// Bessel 위경도 → KATEC 평면 좌표
    private static func project(_ point: Geodetic) -> (x: Double, y: Double) {
        let e2 = Ellipsoid.bessel.e2
        let ep2 = e2 / (1 - e2)
        let lat = point.lat

        let n = Ellipsoid.bessel.a / sqrt(1 - e2 * sin(lat) * sin(lat))
        let t = tan(lat) * tan(lat)
        let c = ep2 * cos(lat) * cos(lat)
        let d = (point.lon - Katec.lon0) * cos(lat)

        let d2 = d * d
        let d4 = d2 * d2

        let east3: Double = (1 - t + c) * d2 * d / 6
        let east5: Double = (5 - 18 * t + t * t + 72 * c - 58 * ep2) * d4 * d / 120
        let east = d + east3 + east5

        let north4: Double = (5 - t + 9 * c + 4 * c * c) * d4 / 24
        let north6: Double = (61 - 58 * t + t * t + 600 * c - 330 * ep2) * d4 * d2 / 720
        let north = d2 / 2 + north4 + north6

        let arc = meridianArc(lat) - meridianArc(Katec.lat0)
        let x = Katec.x0 + Katec.k0 * n * east
        let y = Katec.y0 + Katec.k0 * (arc + n * tan(lat) * north)
        return (x, y)
    }

    /// KATEC 평면 좌표 → Bessel 위경도
    private static func unproject(x: Double, y: Double) -> Geodetic {
        let a = Ellipsoid.bessel.a
        let e2 = Ellipsoid.bessel.e2
        let ep2 = e2 / (1 - e2)
        let e1 = (1 - sqrt(1 - e2)) / (1 + sqrt(1 - e2))

        let m = meridianArc(Katec.lat0) + (y - Katec.y0) / Katec.k0
        let mu = m / (a * (1 - e2 / 4 - 3 * e2 * e2 / 64))
        let phi2: Double = (3 * e1 / 2 - 27 * e1 * e1 * e1 / 32) * sin(2 * mu)
        let phi4: Double = (21 * e1 * e1 / 16) * sin(4 * mu)
        let phi = mu + phi2 + phi4

        let w = 1 - e2 * sin(phi) * sin(phi)
        let n = a / sqrt(w)
        let r = a * (1 - e2) / (w * sqrt(w))
        let t = tan(phi) * tan(phi)
        let c = ep2 * cos(phi) * cos(phi)
        let d = (x - Katec.x0) / (n * Katec.k0)

        let d2 = d * d
        let d4 = d2 * d2

        let lat4: Double = (5 + 3 * t + 10 * c - 4 * c * c - 9 * ep2) * d4 / 24
        let latOffset = d2 / 2 - lat4

        let lon3: Double = (1 + 2 * t + c) * d2 * d / 6
        let lon5: Double = (5 - 2 * c + 28 * t - 3 * c * c + 8 * ep2 + 24 * t * t) * d4 * d / 120
        let lonOffset = d - lon3 + lon5

        return Geodetic(lat: phi - (n * tan(phi) / r) * latOffset, lon: Katec.lon0 + lonOffset / cos(phi))
    }
}
