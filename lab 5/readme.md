# Лабораторна робота №5. Нормалізація бази даних

## Мета
Перевірити базу даних тенісного клубу з ЛР 2 на відповідність 1НФ, 2НФ і 3НФ, виписати функціональні залежності та показати на прикладах, як виглядають порушення кожної форми і як їх виправити.

## Початкова схема і функціональні залежності
Початкова база з ЛР 2 (`client`, `court`, `coach`, `equipment`, `booking`, `booking_equipment`, `payment`) уже відповідала **3НФ**: в усіх клітинках по одному значенню, у `booking_equipment` поле `quantity` залежить від усього складеного ключа, а зайвих транзитивних залежностей немає.

Функціональні залежності таблиць:
- `client`: `client_id -> first_name, last_name, phone, email`
- `court`: `court_id -> court_name, surface_type, is_indoor, hourly_rate`
- `coach`: `coach_id -> first_name, last_name, phone, hourly_rate`
- `equipment`: `equipment_id -> item_name, category, rental_price`
- `booking`: `booking_id -> client_id, court_id, coach_id, booking_date, start_time, end_time, total_price, status`
- `booking_equipment`: `(booking_id, equipment_id) -> quantity`
- `payment`: `payment_id -> booking_id, payment_date, amount, payment_method, status`

## Як показав порушення 1НФ, 2НФ і 3НФ
Оскільки базова схема вже була нормалізована, у файлі `normalize-existing.sql` я спеціально поламав кожну форму всередині транзакції `BEGIN ... ROLLBACK` і показав повернення назад у 3НФ:

- **1НФ (не в 1НФ -> 1НФ):** додав у `booking` масив `equipment_ids INTEGER[]` (`ARRAY[1, 3]`). В одній комірці вийшло кілька значень, на них не повісиш зовнішній ключ і нікуди записати кількість (`quantity`). Після видалення колонки все працює через нормальну таблицю зв'язку `booking_equipment (booking_id, equipment_id, quantity)`.
- **2НФ (1НФ -> 2НФ):** додав у `booking_equipment` зайву колонку `item_name`, яка залежить тільки від `equipment_id`, а не від усього складеного ключа `(booking_id, equipment_id)`. Коли перейменував ракетку в `equipment` на `Ракетка Head Pro`, у `booking_equipment` лишилася стара назва (`old_name` і `current_name` розійшлися). Прибрав `item_name` назад, щоб назва жила тільки в `equipment`.
- **3НФ (2НФ -> 3НФ):** додав у `booking` колонку `court_name` - вийшла транзитивна залежність `booking_id -> court_id -> court_name`. Після перейменування `Корт 3` на `Корт 3 VIP` у бронюваннях 3 і 4 залишилася стара назва. Видалив `court_name` з `booking`, залишив там тільки `court_id`.

## Що ще покращив у схемі
У фінальній `schema.sql` виніс категорії інвентарю в окремий довідник `equipment_category (category PK, category_name)` із залежністю `category -> category_name` і прив'язав `equipment.category` зовнішнім ключем. Так не вийде випадково записати неіснуючу категорію, а назви зберігаються в одному місці.

## Файли
- `schema.sql` - повна підсумкова схема в 3НФ разом з `equipment_category`.
- `categories.sql` - додає в довідник категорії `racket` (Ракетки) і `balls` (М'ячі).
- `normalize-existing.sql` - показує порушення 1НФ, 2НФ, 3НФ, аномалії оновлення та виправлення. Наприкінці `ROLLBACK` відкочує всі тестові зміни, щоб не псувати базу.
