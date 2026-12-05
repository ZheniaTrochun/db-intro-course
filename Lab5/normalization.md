Лабораторна робота №5

Тема: Нормалізація бази даних.

Мета: визначення функціональних залежностей та перевірка відповідності бази даних третій нормальній формі.

1. Початкова схема

Для виконання роботи використано базу даних ресторану з другої лабораторної роботи.

clients — id (PK), name, phone.
restaurant_tables — id (PK), number (UNIQUE), capacity.
menu_items — id (PK), name, price.
orders — id (PK), date, status, client_id (FK), table_id (FK).
order_items — id (PK), quantity, unit_price, order_id (FK), menu_item_id (FK).

2. Функціональні залежності

clients:
id → name, phone.

restaurant_tables:
id → number, capacity.
number → id.

menu_items:
id → name, price.

orders:
id → date, status, client_id, table_id.

order_items:
id → quantity, unit_price, order_id, menu_item_id.

Номер столика є альтернативним ключем.

Поле unit_price зберігає ціну страви на момент замовлення, тому не є зайвим дублюванням поточної ціни страви.

3. Перевірка нормальних форм

1NF — усі атрибути містять атомарні значення. Повторювані групи відсутні.
2NF — усі таблиці відповідають 1NF та мають прості ключі. Часткові залежності відсутні.
3NF — усі таблиці відповідають 2NF. Транзитивні залежності між неключовими атрибутами відсутні.

Усі п'ять таблиць відповідають третій нормальній формі.

4. Етапи нормалізації

Оскільки початкова схема вже нормалізована, для демонстрації етапів розглянуто умовну ненормалізовану таблицю.

Початкова таблиця:

OrderData — order_id (PK), date, status, client_id, client_name, client_phone, table_id, table_number, capacity, список страв.

Перехід до 1NF:

Кожна страва замовлення зберігається в окремому рядку.

OrderData — order_id, position_id, date, status, client_id, client_name, client_phone, table_id, table_number, capacity, menu_item_id, menu_item_name, price, quantity, unit_price.

Складений первинний ключ — order_id, position_id. Номер позиції є унікальним у межах замовлення.

Перехід до 2NF:

Дані замовлення залежать лише від order_id. Для усунення часткових залежностей таблицю розділено на дві:
orders — id (PK), date, status, client_id, client_name, client_phone, table_id, table_number, capacity.
order_items — order_id (PK, FK), position_id (PK), menu_item_id, menu_item_name, price, quantity, unit_price.

Перехід до 3NF:
Дані клієнта залежать від client_id, дані столика — від table_id, а назва та поточна ціна страви — від menu_item_id.
Для усунення транзитивних залежностей ці дані винесено в окремі таблиці.
Для позицій замовлення використано окремий унікальний ідентифікатор id.

Остаточна схема:
clients — id (PK), name, phone.
restaurant_tables — id (PK), number (UNIQUE), capacity.
menu_items — id (PK), name, price.
orders — id (PK), date, status, client_id (FK), table_id (FK).
order_items — id (PK), quantity, unit_price, order_id (FK), menu_item_id (FK).

Остаточна схема відповідає схемі другої лабораторної роботи.

5. SQL-скрипт

[normalized.sql](normalized.sql) — створення нормалізованої схеми бази даних.

Команди ALTER TABLE та DROP TABLE не використовувалися, оскільки початкова схема вже відповідає 3NF.

6. ER-діаграма

![ER-діаграма](diagram.png)

7. Перевірка

Для перевірки створено окрему базу даних restaurant_normalized.
Таблиці створено та заповнено тестовими даними другої лабораторної роботи.
У кожній таблиці міститься по 5 записів.
Перевірено виконання INNER JOIN та роботу обмежень CHECK, UNIQUE і FOREIGN KEY.

Порядок запуску: виконати normalized.sql у порожній базі restaurant_normalized, після чого виконати insert.sql з другої лабораторної роботи.

Висновок: визначено функціональні залежності та розглянуто етапи нормалізації. Встановлено, що схема бази даних ресторану відповідає третій нормальній формі.