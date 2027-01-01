<p align="center">
  <img src="docs/icon.png" width="160" alt="싸유 앱 아이콘">
</p>

<h1 align="center">싸유</h1>

<p align="center"><b>내 주변 주유소 가격을 지도 한 화면에서 비교하는 iOS 앱</b></p>

<p align="center">
  <a href="https://apps.apple.com/kr/app/id6762500160"><img src="https://toolbox.marketingtools.apple.com/api/badges/download-on-the-app-store/black/ko-kr?size=250x83" width="200" alt="App Store에서 다운로드"></a>
</p>

## 소개

싸유는 오피넷의 유가 정보를 지도 위에 보여주는 앱입니다. 유가가 크게 오르던 시기에, 내 주변에서 어디가 싼지 한눈에 비교하고 싶어서 만들었습니다.

## 주요 기능

### 주변 주유소 비교

<p>
  <img src="docs/map.png" width="31%" alt="가격이 색으로 구분된 지도">
  <img src="docs/list.png" width="31%" alt="가격순 주유소 목록">
</p>

- 주변 평균보다 싸면 초록색, 비슷하면 주황색, 비싸면 빨간색으로 지도에 표시합니다.
- 지도를 움직이면 그 지역의 주유소를 다시 찾습니다.
- 휘발유, 경유, LPG, 고급휘발유를 골라 최저가와 평균가를 확인합니다.
- 주변 주유소를 가격순이나 거리순으로 정렬합니다.

### 검색과 필터

<p>
  <img src="docs/search.png" width="31%" alt="서현을 검색해 나온 주유소와 장소">
  <img src="docs/filter.png" width="31%" alt="가격 기준과 브랜드 필터">
</p>

- 검색창에 이름을 입력하면 주유소와 장소를 함께 보여줍니다. 최근 검색어도 저장됩니다.
- 초록색으로 표시할 가격 기준을 정합니다.
- 원하는 브랜드의 주유소만 골라 봅니다.
- 검색 반경을 직접 정하거나, 지도 확대 정도에 맞춰 자동으로 조절합니다.

### 주유소 상세와 주유 기록

<p>
  <img src="docs/detail.png" width="31%" alt="길찾기, 공유, 주유 기록 추가 버튼이 있는 상세 화면">
  <img src="docs/log-input.png" width="31%" alt="주유량을 입력해 금액이 계산된 화면">
  <img src="docs/log.png" width="31%" alt="월별 주유 기록">
</p>

- 상세 화면에서 주소와 거리를 확인하고, 길찾기, 전화, 공유로 바로 이어집니다.
- 주유량을 입력하면 결제 금액을 계산해 기록합니다.
- 주유 횟수, 주유량, 지출, 평균 단가를 월별로 보고, 전체 누적도 확인합니다.

### 즐겨찾기와 위젯

<p>
  <img src="docs/favorites.png" width="31%" alt="즐겨찾기한 주유소 목록">
  <img src="docs/widget.png" width="31%" alt="홈 화면의 주변 최저가 위젯과 즐겨찾기 위젯">
</p>

- 하트를 눌러 자주 가는 주유소를 모아 봅니다.
- 주변 최저가와 즐겨찾기 주유소의 가격을 홈 화면 위젯으로 확인합니다.

## 주의사항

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
