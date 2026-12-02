# Жасанды интеллект технологияларын қолдану арқылы автокөліктерді қысқа мерзімді жалға алу және броньдау мобильді қосымшасы

Бұл мобильді қосымша автокөлікті қысқа мерзімге тез іздеу, броньдау және төлеу мәселесін шешеді. Жасанды интеллект пайдаланушының қалауына сай автокөлік ұсынады. Қосымша жүргізушілерге және жалға беру қызметінің қызметкерлеріне арналған.

## Мақсаты
Жасанды интеллект көмегімен автокөлікті қысқа мерзімге жалға алу және броньдау процесін жылдам әрі ыңғайлы ету.

## Пайдаланушылар
- Клиент (жалға алушы)
- Менеджер
- Әкімші

## Талаптар
1. Клиент жүйеге тіркеліп, жүргізуші куәлігінің деректерін енгізеді.
2. Клиент орны мен уақытын көрсетіп, бос автокөліктерді іздейді.
3. Жүйе жасанды интеллект арқылы клиентке сәйкес автокөліктерді ұсынады.
4. Клиент таңдаған автокөлігін белгілі уақытқа броньдайды.
5. Клиент жалға алу ақысын қосымша арқылы төлейді.
6. Жүйе клиентке броньдау нәтижесі туралы хабарлама жібереді.
7. Менеджер клиенттің жүргізуші куәлігін тексеріп, растайды.
8. Әкімші автокөліктерді қосады, өзгертеді және өшіреді.
Т1-Т8 белгілері «Талаптар» бөліміндегі 1-8 тармақтарға сәйкес келеді.

## Құжаттама
- [Activity: автокөлікті броньдау](docs/analysis/activity-book-car.png)
- [Sequence: автокөлікті броньдау](docs/analysis/sequence-book-car.png)

- [DFD: контекстік диаграмма](docs/analysis/dfd-context.png)
- [DFD: 0-деңгей](docs/analysis/dfd-level0.png)
- [DFD: 1-деңгей (2.0 Автокөлікті броньдау)](docs/analysis/dfd-level1.png)
- [ERD: деректер қорының диаграммасы](docs/database/erd.png)
- [SQL: кестелер, тестілік деректер және сұраныстар](docs/database/schema.sql)
- [SQL сұраныстарының нәтижесі](docs/database/query-results.png)

### DFD қоймалары және деректер қорының кестелері
| DFD қоймасы | Кесте (ERD және schema.sql) |
|---|---|
| D1 Клиенттер | clients |
| D2 Автокөліктер | cars |
| D3 Броньдар | bookings |
| D4 Төлемдер | payments |

## Интерфейс

- [Навигация диаграммасы](docs/ui/navigation.png)
- Экран макеттері:
  - [01 Кіру](docs/ui/screens/01-login.png)
  - [01 Тіркелу](docs/ui/screens/01-register.png)
  - [01 Тіркелу: тексеру хабарламалары](docs/ui/screens/01-register-errors.png)
  - [02 Іздеу](docs/ui/screens/02-home.png)
  - [03 Ұсынылған автокөліктер](docs/ui/screens/03-cars-list.png)
  - [04 Броньдау формасы](docs/ui/screens/04-booking.png)
  - [05 Нәтиже: сәтті](docs/ui/screens/05-result-success.png)
  - [05 Нәтиже: төлем қатесі](docs/ui/screens/05-result-payment-error.png)
  - [06 Менеджер: куәліктерді тексеру](docs/ui/screens/06-manager-licenses.png)
  - [07 Әкімші: автокөліктерді басқару](docs/ui/screens/07-admin-cars.png)

### Түстер кестесі (status мәндері)

Интерфейсте 5 түс қолданылады: көк (негізгі батырмалар мен тақырып), жасыл, сары, қызыл және сұр (status мәндері).

| Status мәні (schema.sql) | Баған | Экрандағы атауы | Түсі |
|---|---|---|---|
| approved | clients.license_status | Расталды | Жасыл `#16A34A` |
| available | cars.status | Бос | Жасыл `#16A34A` |
| confirmed | bookings.status | Бекітілді | Жасыл `#16A34A` |
| success | payments.status | Сәтті | Жасыл `#16A34A` |
| pending | clients.license_status, bookings.status | Күтуде | Сары `#F59E0B` |
| rejected | clients.license_status | Қабылданбады | Қызыл `#DC2626` |
| cancelled | bookings.status | Бас тартылды | Қызыл `#DC2626` |
| failed | payments.status | Сәтсіз | Қызыл `#DC2626` |
| maintenance | cars.status | Жөндеуде | Сұр `#6B7280` |

### Сәйкестік кестесі (экран, талап, кесте және бағандар)

| Экран | Талап | Кесте | Бағандар |
|---|---|---|---|
| 01 Кіру және тіркеу | Т1 | clients | full_name, phone, email, license_number, license_expiry (license_status бастапқыда pending) |
| 02 Іздеу | Т2 | cars, bookings | cars.location; bookings.start_time, bookings.end_time |
| 03 Ұсынылған автокөліктер | Т3 | cars, car_features, car_feature_links | brand, model, location, price_per_hour, status; car_features.name |
| 04 Броньдау және төлем формасы | Т4, Т5 | bookings, cars, payments | car_id, start_time, end_time, status, total_price; payments.amount |
| 05 Нәтиже | Т5, Т6 | bookings, payments, cars, clients | booking_id, start_time, end_time, status, total_price; payments.status; cars.brand, cars.model; clients.email |
| 06 Менеджер: куәліктерді тексеру | Т7 | clients, staff | full_name, license_number, license_expiry, license_status, verified_by |
| 07 Әкімші: автокөліктерді басқару | Т8 | cars | brand, model, plate_number, price_per_hour, location, status, added_by |