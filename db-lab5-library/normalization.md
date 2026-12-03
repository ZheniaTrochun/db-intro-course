# Лабораторна 5. Нормалізація бібліотеки

Брюховецький Євген Вадимович, ІМ-51.

## 1. Аналіз попередньої схеми

У [лабораторній 2](https://github.com/zxromxnd/db-intro-course/blob/lab2-library/db-lab2-library/schema.sql) уже розділено видання, фізичні примірники, авторів, авторство, читачів і видачі. Дублювання телефону в різних читачів не є порушенням нормалізації: спільний контакт дозволений, залежності phone -> reader_id немає. Повтор назви видавництва сам собою теж не доводить транзитивну залежність: інших атрибутів видавництва в цій схемі немає.

Мінімальне покриття нетривіальних функціональних залежностей наведено нижче. Позначення X -> {a,b} скорочує дві залежності X -> a та X -> b з одиночними правими частинами. Тривіальні та похідні залежності не дублюються.

| Таблиця | Кандидатний ключ | Мінімальне покриття ФЗ | Найвища встановлена форма за ФЗ |
|---|---|---|---|
| author | author_id | author_id -> {given_name, family_name, pen_name} | BCNF |
| edition | edition_id | edition_id -> {title, language, publication_year, publisher_name} | BCNF |
| authorship | (author_id, edition_id) | Нетривіальних ФЗ немає: лише два ключові поля | BCNF |
| copy | inventory_number | inventory_number -> edition_id | BCNF |
| reader | reader_id | reader_id -> {given_name, family_name, phone} | BCNF |
| loan | loan_id | loan_id -> {reader_id, inventory_number, issued_on, due_on, returned_on} | BCNF |

Для кожної таблиці: 1NF виконана через атомарні поля; 2NF - немає залежності неключового атрибута від частини кандидатного ключа; 3NF - немає неключового детермінанта неключових атрибутів. Усі нетривіальні детермінанти є ключами, отже BCNF. Частковий індекс активної видачі не робить inventory_number ключем усієї історії. Однакові імена, назви й телефони не створюють додаткових ключів. NULL означає відсутню відомість, а не багатозначне поле.

## 2. Вихідний ненормалізований каталог для демонстрації

Робочі таблиці не змінюємо штучно. Для практичного переходу між формами [normalize.sql](normalize.sql) будує з реальних даних окремі навчальні картки каталогу:

catalog_raw(edition_id PK, title, language, publication_year, publisher_name, copies[], authors[]).

copies - повторювана група інвентарних номерів; authors - група структур (author_id, given_name, family_name, pen_name). У сенсі завдання це UNF: списки не є атомарними атрибутами предметної моделі. ФЗ на рівні картки: edition_id -> {title, language, publication_year, publisher_name, copies, authors}. Усередині авторів: author_id -> {given_name, family_name, pen_name}; для примірника inventory_number -> edition_id. Масиви - лише транспортна форма навчального імпорту, не нова робоча схема.

Аномалії: один автор повторюється в картках різних видань; виправлення імені лише в одній картці створює суперечність. Неможливо додати окремий примірник без зміни списку. Видалення картки видаляє вкладені відомості про автора, якщо вони ніде більше не збережені.

## 3. Перехід до 1NF

Розгортаємо дві групи окремо, щоб автори не множили примірники:

copy_flat(inventory_number PK, edition_id, title, language, publication_year, publisher_name).

authorship_flat(author_id PK-part, edition_id PK-part, title, language, publication_year, publisher_name, given_name, family_name, pen_name).

У copy_flat мінімальні ФЗ: inventory_number -> edition_id; edition_id -> {title, language, publication_year, publisher_name}. Ключ inventory_number простий: форма 2NF, але не 3NF через транзитивну залежність.

У authorship_flat: author_id -> {given_name, family_name, pen_name}; edition_id -> {title, language, publication_year, publisher_name}. Ключ (author_id, edition_id). Обидві групи атрибутів залежать лише від частини ключа, тому найвища форма 1NF. Повторне авторство тієї самої пари заборонене.

## 4. Перехід до 2NF

Виділяємо author_2nf(author_id PK, given_name, family_name, pen_name) та edition_2nf(edition_id PK, title, language, publication_year, publisher_name). В authorship_2nf залишаємо лише (author_id, edition_id) як складений PK. Їхні ФЗ збігаються з таблицею розділу 1; усі три відношення вже BCNF. copy_2nf ще містить опис видання і поки лише у 2NF.

Видання беремо з copy_flat, а не лише authorship_flat: інакше загубили б видання 6 з невідомим авторством. ALTER TABLE у скрипті видаляє з authorship_flat атрибути, які вже перенесені до батьківських таблиць. Ім'я автора тепер змінюється в одному рядку.

## 5. Перехід до 3NF

З copy_2nf через ALTER TABLE прибираємо title, language, publication_year, publisher_name: їх уже збережено в edition_2nf. Отримуємо copy_3nf(inventory_number PK, edition_id FK). Додаємо FK у copy_3nf та authorship_3nf. Читачі й видачі залишаються як у розділі 1, бо не мали порушень.

Декомпозиція copy_flat без втрат: спільний edition_id є ключем edition. Аналогічно виділення author та edition з authorship_flat є декомпозиціями за ключами відповідних таблиць. ФЗ збережені локально: кожну перевіряє окреме відношення. Зв'язки M:N зберігає authorship. Рядки без автора не зникають, бо copy і edition не залежать від наявності authorship.

Підсумкова робоча схема залишається тією самою, що в лабораторній 2. Її повний автономний DDL - [schema-3nf.sql](schema-3nf.sql), включно PK/FK, CHECK, індексами й бізнес-правилами. Не додаємо зайві ALTER до робочих таблиць, які вже відповідають 3NF. Усі зміни демонстраційних таблиць та ALTER наведено у normalize.sql.

## 6. Фінальна ER-схема

![Схема бібліотеки у 3NF](model/library-3nf.png)

[SVG](model/library-3nf.svg), [опис DOT](model/library-3nf.dot). Склад сутностей і зв'язків збігається з першою лабораторною: аналіз підтвердив обрану декомпозицію. Діаграма тут показує результат нормалізації навчального каталогу.

## 7. Перевірка та відтворення

```powershell
$env:DATABASE_URL='postgresql://postgres:password123@localhost:5432/library_labs'
node db-lab2-library/run.cjs db-lab5-library/normalize.sql
```

Скрипт порівнює всі чотири відновлені відношення з початковими через двобічний EXCEPT ALL; різниця спричиняє помилку. Наприкінці ROLLBACK прибирає тимчасові об'єкти. [Результат](results/normalization.txt) підтверджує відсутність втрат, 5 авторів, 6 видань, 6 авторств, 8 примірників; читачів 6, видач 10.

Повний DDL також перевіряється у новій окремій базі разом із seed.sql лабораторної 2 та її verify.cjs. [Результати перевірки фінального DDL](results/schema-verification.txt).

Вимоги щодо ФЗ, нормальних форм, проміжних ключів, ALTER, фінального CREATE TABLE і діаграми покрито розділами 1-7. Практичну декомпозицію виконано на навчальному імпорті, оскільки в попередній робочій схемі порушень 3NF не виявлено. [Завдання курсу](https://github.com/ZheniaTrochun/db-intro-course/blob/fcbed425a9f1470751ce84dd850e9a7b230f24ee/labs/5%20-%20Normalization/lab_5.md).

## Підготовка окремої гілки PR

Цей PR містить лише файли лабораторної 5. Залежності попередніх робіт отримати з їхніх гілок. Команди виконати з кореня власної локальної копії репозиторію перед наведеним вище запуском. Вони додають файли лише до робочої папки, без коміту.

```powershell
git fetch https://github.com/zxromxnd/db-intro-course.git lab2-library
git restore --source=FETCH_HEAD --worktree -- db-lab2-library
npm ci --prefix db-lab2-library
```

Для нової порожньої бази спочатку задати DATABASE_URL і завантажити схему та дані:

```powershell
$env:DATABASE_URL='postgresql://postgres:password123@localhost:5432/library_labs'
node db-lab2-library/run.cjs db-lab2-library/schema.sql db-lab2-library/seed.sql
```

Потім виконати команди перевірки цієї лабораторної. Схему й seed повторно в заповнену базу не завантажувати.
