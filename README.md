# Карго апп

Гадаадаас ирж буй ачааг бүртгэж, явцыг нь хянах Flutter апп. Хоёр ролетой:

- **Хэрэглэгч** — бүртгүүлж, өөрийн ачааг нэмж, засаж, устгаж, явцыг нь хянана.
- **Админ** — бүх ачааг харж, хайж, шүүж, жинлэж, төлөвийг урагшлуулна.

## Ажиллуулах

```bash
flutter pub get
flutter run           
flutter test           
flutter analyze         
flutter build apk --release
```

APK: `build/app/outputs/flutter-apk/app-release.apk`

## Админы туршилтын бүртгэл

Өгөгдлийн сан анх үүсэхэд автоматаар нэмэгдэнэ (`lib/data/app_database.dart`).

| Утас | Нууц үг |
|---|---|
| 99999999 | admin123 |

## Оюутны код ба тариф

- Оюутны код: `23B1NUM1414` (сүүлийн цифр: 4)
- 1 кг-ийн тариф: 2500 + 100 × 4 = **2900₮**
- Жишээ: 2.5 кг → 7,250₮; 1 кг → 3,000₮ (доод үнэ); 10 кг → 29,000₮
- Үнэ = жин × тариф, бүхэл төгрөгт дугуйлна, хамгийн багадаа 3000₮

Тарифыг `lib/utils/price.dart` доторх `studentCodeLastDigit`-ээр солино.

## Давхаргууд

```
Дэлгэц (screens, widgets)   — зөвхөн UI, SQL байхгүй
        ↓ context.read / watch
Provider (providers)        — төлөв: жагсаалт, ачаалж буй, алдаа
        ↓
Repository (data)           — бүх SQL, параметртэй query (?)
        ↓                    ↘ CloudSync (data/cloud_sync.dart)
SQLite (sqflite)              Firebase: Auth + Firestore (хуулбар)
```

Дүрэм ба эрхийн шалгалт (`lib/utils/parcel_rules.dart`) Flutter, SQL-гүй тул unit тестээр шалгагдана.

## Хавтасны бүтэц

```
lib/
  main.dart                 # апп эхлэх, provider-ууд
  router.dart               # go_router, роль шалгах redirect
  models/                   # AppUser, Parcel, StatusHistory, ParcelStatus, UserRole
  data/
    db_schema.dart          # хүснэгтүүд (CREATE TABLE)
    app_database.dart       # сан нээх, админ үүсгэх
    cloud_sync.dart         # Firebase Auth нэвтрэлт, Firestore руу хуулах
    user_repository.dart    # бүртгүүлэх, нэвтрэх SQL
    parcel_repository.dart  # ачаа, төлөв, түүхийн SQL
  providers/
    auth_provider.dart      # нэвтэрсэн хэрэглэгч, нэвтэрсэн хэвээр байх
    user_parcels_provider.dart
    admin_parcels_provider.dart
  screens/
    login_screen.dart, register_screen.dart
    user/                   # нүүр, ачаа нэмэх/засах, дэлгэрэнгүй
    admin/                  # бүх ачаа, ачаа удирдах (жин, төлөв)
  widgets/                  # төлөвийн шошго, түүх, ачаалж/алдаа/хоосон
  utils/                    # үнэ, validator, hash, дүрэм, формат
  firebase_options.dart     # flutterfire configure үүсгэсэн тохиргоо
test/                       # unit ба widget тестүүд
firestore.rules             # Firebase Security Rules
```

## Өгөгдлийн сан

| Хүснэгт | Багана |
|---|---|
| users | id, name, phone (UNIQUE), password_hash, role (user/admin) |
| parcels | id, user_id → users, track_code (UNIQUE), description, status, weight_kg, price, created_at |
| status_history | id, parcel_id → parcels, status, changed_at |

- Нууц үгийг SHA-256 hash хийж хадгална, ил текст биш.
- Ачаа нэмэх ба төлөв солих үед `parcels` ба `status_history`-г **нэг transaction**-д бичнэ.
- CHECK: төлөв зөвхөн 5 утгын нэг, жин 0 < жин ≤ 1000.

## Firebase

- Төсөл: `cargo-23b1num1414`
- Апп өгөгдлөө **SQLite-аас уншина**. Ачаа нэмэх, засах, устгах, жинлэх, төлөв солих бүрийн
  дараа тухайн ачааг Firestore-ийн `parcels/{id}` баримтад **хуулна** (түүх нь `history` талбарт).
- Нэвтрэх үед Firebase Auth-д бас нэвтэрнэ. Firebase email шаарддаг тул утсыг email болгоно:
  `99112233` → `99112233@cargo.app`. Нууц үгийг Firebase өөрөө hash хийж хадгална.
- `users/{uid}` баримтад нэр, утас, **role** хадгална.
- Интернэтгүй үед апп SQLite-аар ажилласаар байна, Firestore бичилтээ дараалалд хийгээд холбогдохоор илгээнэ.

### Security Rules (`firestore.rules`)

| Хэн | Юу хийж болно |
|---|---|
| Нэвтрээгүй | Юу ч болохгүй |
| Хэрэглэгч | Зөвхөн өөрийн ачааг унших; «Бүртгүүлсэн» төлөвтэй нэмэх; «Бүртгүүлсэн» үед засах, устгах. Төлөв, жин өөрчлөх, өөрийгөө админ болгох боломжгүй |
| Админ (`role == 'admin'`) | Бүх ачаа, хэрэглэгчийг унших; төлөвийг зөвхөн нэг алхам урагшлуулах; жинг «Агуулахад ирсэн» үед (0 < жин ≤ 1000); жингүй ачааг «Тээвэрлэж байна» болгохгүй |

Админ роль зөвхөн `99999999@cargo.app` бүртгэлд олгогдоно. Дүрмийг Firestore emulator дээр 35 тохиолдлоор шалгасан.

Дүрмийг байршуулах:

```bash
firebase deploy --only firestore:rules
```

## Ашигласан сангууд

| Сан | Юунд |
|---|---|
| provider | төлөв удирдлага |
| go_router | навигаци, роль хамгаалалт |
| sqflite, path | SQLite өгөгдлийн сан |
| crypto | нууц үг SHA-256 hash |
| shared_preferences | нэвтэрсэн хэрэглэгчийн id-г хадгалж, апп дахин нээхэд нэвтэрсэн хэвээр байлгах |
| firebase_core, firebase_auth, cloud_firestore | Firebase-д нэвтрэх, Firestore-д хуулбар хадгалах (даалгаврын шаардлага) |
| sqflite_common_ffi (зөвхөн тест) | repository-г утасгүйгээр компьютер дээр жинхэнэ SQLite-аар тестлэх |

## Тестүүд

`flutter test` — 38 тест, бүгд ногоон:

- `price_test.dart` — үнэ, тариф (даалгаврын 3 жишээ)
- `validators_test.dart` — утас, нууц үг, трак код, жин
- `parcel_rules_test.dart` — төлөвийн дүрэм, эрхийн шалгалт, router redirect
- `password_test.dart`, `format_test.dart`, `parcel_status_test.dart`
- `repository_test.dart` — SQL: бүртгэл, давхар утас/трак код, бүтэн урсгал, хайлт
- `login_screen_test.dart` — widget тест

## Дэлгэцийн зураг

| Нэвтрэх | Хэрэглэгчийн нүүр | Ачааны дэлгэрэнгүй |
|---|---|---|
| ![](docs/screenshots/login.png) | ![](docs/screenshots/user_home.png) | ![](docs/screenshots/user_detail.png) |

| Админы нүүр | Жин бүртгэх | Төлөв солих |
|---|---|---|
| ![](docs/screenshots/admin_home.png) | ![](docs/screenshots/admin_weight.png) | ![](docs/screenshots/admin_status.png) |

## Хийж амжаагүй зүйл

- Firebase-ээс өгөгдөл буцааж татахгүй (зөвхөн хуулбар). Өөр утсан дээр нэвтэрвэл SQLite хоосон байна.

## AI хэрэгсэл ашигласан байдал

- Claude Code — repository, provider, дэлгэц, Firebase, тест бичихэд тусалсан.
  Кодыг уншиж, ойлгож, эмулятор дээр туршсан.