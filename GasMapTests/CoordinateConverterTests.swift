import XCTest
import CoreLocation
@testable import GasMap

/// 오피넷(KATEC) 좌표와 GPS(WGS84) 좌표가 서로 정확히 변환되는지 확인합니다.
/// 정답은 앱 코드가 아니라 좌표 변환 라이브러리 pyproj로 계산한 값입니다.
@MainActor
final class CoordinateConverterTests: XCTestCase {

    /// 허용 오차(미터)
    private let tolerance = 10.0

    /// 같은 장소를 두 좌표계로 적은 정답표
    private let places: [(name: String, lat: Double, lon: Double, x: Double, y: Double)] = [
        ("서울", 37.5665, 126.9780, 309910.1, 552073.3),
        ("부산", 35.1796, 129.0756, 498164.7, 287275.0),
        ("제주", 33.4996, 126.5312, 263722.2, 101365.1)
    ]

    // 핀을 찍을 때 쓰는 변환: 오피넷 → GPS
    func test_오피넷좌표를_GPS좌표로_바꾸면_실제위치와_같다() {
        for place in places {
            // 준비
            let expected = CLLocation(latitude: place.lat, longitude: place.lon)

            // 실행
            let result = CoordinateConverter.katecToWGS84(x: place.x, y: place.y)

            // 확인: 두 위치 사이의 거리가 허용 오차 안인가?
            let actual = CLLocation(latitude: result.latitude, longitude: result.longitude)
            let error = actual.distance(from: expected)
            XCTAssertLessThan(error, tolerance, "\(place.name): \(Int(error))m 어긋남")
        }
    }

    // 주변 주유소를 조회할 때 쓰는 변환: GPS → 오피넷
    func test_GPS좌표를_오피넷좌표로_바꾸면_정답과_같다() {
        for place in places {
            // 실행
            let result = CoordinateConverter.convertWGS84ToKATEC(lat: place.lat, lon: place.lon)

            // 확인: KATEC은 단위가 미터라서 피타고라스로 거리를 구할 수 있다
            let error = hypot(result.x - place.x, result.y - place.y)
            XCTAssertLessThan(error, tolerance, "\(place.name): \(Int(error))m 어긋남")
        }
    }
}
