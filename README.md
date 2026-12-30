<p align="center">
  <img src="GasMap/Assets.xcassets/AppIcon.appiconset/512.png" width="160" alt="싸유 앱 아이콘">
</p>

<h1 align="center">싸유</h1>

<p align="center"><b>내 주변 주유소 가격을 지도 한 화면에서 비교하는 iOS 앱</b></p>

<p align="center">
  <a href="https://apps.apple.com/kr/app/id6762500160"><img src="https://toolbox.marketingtools.apple.com/api/badges/download-on-the-app-store/black/ko-kr?size=250x83" height="48" alt="App Store에서 다운로드"></a>
</p>

## 소개

싸유는 오피넷의 유가 정보를 지도 위에 보여주는 앱입니다. 유가가 크게 오르던 시기에, 내 주변에서 어디가 싼지 한눈에 비교하고 싶어서 만들었습니다.

## 화면

| 지도에서 비교 | 가격순 목록 | 필터 | 주유 기록 |
| :---: | :---: | :---: | :---: |
| <img src="docs/map.png" width="200" alt="가격이 색으로 구분된 지도"> | <img src="docs/list.png" width="200" alt="가격순 주유소 목록"> | <img src="docs/filter.png" width="200" alt="가격 기준과 브랜드 필터"> | <img src="docs/log.png" width="200" alt="월별 주유 기록"> |

## 주요 기능

- **지도에서 가격 비교:** 주변 평균보다 싸면 초록색, 비슷하면 주황색, 비싸면 빨간색으로 보여줍니다.
- **가격순·거리순 목록:** 휘발유, 경유, LPG, 고급휘발유의 최저가와 평균가를 함께 보여줍니다.
- **필터:** 원하는 브랜드만 보고, 평균보다 얼마나 싸야 초록색으로 표시할지 정할 수 있습니다.
- **주유 기록:** 주유량을 입력하면 금액을 계산하고, 횟수와 지출을 월별로 보여줍니다.
- **검색:** 장소나 주유소 이름으로 찾습니다.
- **즐겨찾기와 위젯:** 자주 가는 주유소와 주변 최저가를 홈 화면에서 확인합니다.
- **길찾기와 공유:** 주유소까지 길을 찾거나 가격 정보를 공유합니다.

## 알아 두세요

- 가격은 오피넷에 반영된 정보라 실제 판매 가격과 다를 수 있습니다.
- 주유소는 지도 중심에서 최대 5km까지 조회합니다.
- 위젯에는 앱에서 마지막으로 조회한 가격이 표시됩니다.
- 오피넷 API의 하루 호출 한도를 넘으면 가격이 표시되지 않을 수 있습니다.

## 개발 정보

| 구분 | 내용 |
| --- | --- |
| 지원 버전 | iOS 17.6 이상 |
| 화면 | SwiftUI, MapKit, WidgetKit |
| 구조 | MVVM |
| 비동기 | Swift Concurrency |
| 위치·저장 | CoreLocation, UserDefaults, App Group |
| 테스트 | XCTest |
| 외부 라이브러리 | 없음 |

```
GasMap
├── Model        # 주유소, 주유 기록, 검색 기록
├── View         # 지도, 바텀시트, 상세, 검색
├── ViewModel    # 조회, 정렬, 즐겨찾기 등 화면 상태
├── Service      # 오피넷 API, 좌표 변환
└── Manager      # 위치 권한, 햅틱
GasMapWidget     # 주변 최저가, 즐겨찾기 위젯
GasMapTests      # 좌표 변환 테스트
```

### 실행 방법

1. [오피넷](https://www.opinet.co.kr)에서 API 키를 발급받습니다.
2. `GasMap/Secrets.xcconfig` 파일을 만들고 키를 넣습니다. 이 파일은 Git에 올라가지 않습니다.
   ```
   APIKey = 발급받은_키
   ```
3. `GasMap.xcodeproj`를 열고 실행합니다.

## 안내

- 유가 정보 출처: [오피넷](https://www.opinet.co.kr) (한국석유공사)
- [개인정보 처리방침](privacy-policy.md)
- 이 저장소는 포트폴리오 목적으로 공개했습니다. 코드의 무단 사용과 재배포를 허용하지 않습니다.
