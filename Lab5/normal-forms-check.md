## 1NF

База даних перебуває в 1НФ, якщо всі атрибути атомарні (неподільні), відсутні масиви чи списки значень в одному полі, а кожна таблиця має первинний ключ

- Кожна з 13 таблиць має чітко визначений первинний ключ
- Кожне поле є неподільним і не має в собі списків чи переліків

### 1NF - true

## 2NF

База даних перебуває в 2НФ, якщо вона в 1НФ і жоден неключовий атрибут не залежить лише від частини будь-якого потенційного ключа:

- З 13 таблиць 8 мають єдиний PK та потенційні ключі не є складеними, тож задовольняють умові 2НФ
- 3 асоціативні таблиці мають складений потенційний ключ, але не мають залежних атрибутів, тож також задовільняють умові 2НФ
- 2 асоціативні таблиці підписок (on_user_subscription та on_genre_subscription) мають складений потенційний ключ та атрибути тож потребуються перевірки. 
Знаючи лише жанр, або лише користувача неможливо возначити дату підписки, так само як і налаштування сповіщень. Для іншої таблиці: знаючи лише підписника, чи того, на кого підписались ми не можемо однозначно визначити дату підписки чи параметри сповіщень. Тож:
	* (subscriber_id, subscribed_on_id) -> subscription_date,
	* (subscriber_id, subscribed_on_id) -> notification_sttings,
	* (subscriber_id, genre_id) -> subscription_date,
	* (subscriber_id, genre_id) -> notification_sttings

### 2NF - true

## 3NF

База даних перебуває в 3НФ, якщо вона в 2НФ і відсутні транзитивні залежності

Перевірка по таблицях:
### users:
**Потенційні ключі:** id, nickname, email
**Неключові поля:** pass_hash, role

- id -> nickname
- id -> email
- id -> pass_hash
- id -> role
- nickname -> pass_hash
- nickname -> role
- email -> pass_hash
- email -> role
- nickname -> id
- nickname -> email
- email -> id
- email -> nickname

id -> nickname -> pass_hash/role та id -> email -> pass_hash/role не є порушенням 3НФ, так як nickname та email є потенційними ключами


### user_profile:
**Потенційні ключі:** user_id, phone
**Неключові поля:** avatar_image_url, profile_description, name, surname

- user_id -> avatar_image_url
- user_id -> profile_description
- user_id -> name
- user_id -> surname
- user_id -> phone
- phone -> user_id
- phone -> avatar_image_url
- phone -> profile_description
- phone -> name
- phone -> surname

Залежності через phone не порушують 3НФ, оскільки phone є потенційним ключем, а між іншими неключовими полями залежностей немає

### user_subscription:
**Потенційні ключі:** user_id
**Неключові поля:** subscription_date, next_pay, plan

- user_id -> subscription_date
- user_id -> next_pay
- user_id -> plan

Неключові поля залежать лише від потенційного ключа - умова 3НФ виконується

### book:
**Потенційні ключі:** isbn, title
**Неключові поля:** status, subscription_level

- isbn -> title
- isbn -> status
- isbn -> subscription_level
- title -> isbn
- title -> status
- title -> subscription_level

Неключові поля залежать лише від потенційних ключів - умова 3НФ виконується

### book_metadata:
**Потенційні ключі:** book_isbn
**Неключові поля:** description, publication_date, pages, language

- book_isbn -> description
- book_isbn -> publication_date
- book_isbn -> pages
- book_isbn -> language

Неключові поля залежать лише від потенційного ключа - умова 3НФ виконується

### genre:
**Потенційні ключі:** id
**Неключові поля:** parent_genre_id, title, description

- id -> parent_genre_id
- id -> title
- id -> description

Неключові поля залежать лише від потенційного ключа - умова 3НФ виконується

### shelf:
**Потенційні ключі:** id
**Неключові поля:** user_id, title, description

- id -> user_id
- id -> title
- id -> description

Неключові поля залежать лише від потенційного ключа - умова 3НФ виконується

### rate:
**Потенційні ключі:** id
**Неключові поля:** user_id, book_isbn, text, rating, type, status

- id -> user_id
- id -> book_isbn
- id -> text
- id -> rating
- id -> type
- id -> status

Неключові поля залежать лише від потенційного ключа - умова 3НФ виконується

### book_author:
**Потенційні ключі:** id, (user_id, book_isbn)
**Неключові поля:** -

Асоціативна таблиця не має некулючових полів тож автоматично виконує вимоги 3НФ


### book_on_shelf:
**Потенційні ключі:** id, (book_isbn, shelf_id)
**Неключові поля:** -

Асоціативна таблиця не має некулючових полів тож автоматично виконує вимоги 3НФ


### book_genre:
**Потенційні ключі:** id, (book_isbn, genre_id)
**Неключові поля:** -

Асоціативна таблиця не має некулючових полів тож автоматично виконує вимоги 3НФ


### on_user_subscription:
**Потенційні ключі:** subscription_id, (subscriber_id, subscribed_on_id)
**Неключові поля:** subscription_date, notification_settings

- subscription_id -> subscriber_id
- subscription_id -> subscribed_on_id
- subscription_id -> subscription_date
- subscription_id -> notification_settings
- (subscriber_id, subscribed_on_id) -> subscription_id
- (subscriber_id, subscribed_on_id) -> subscription_date
- (subscriber_id, subscribed_on_id) -> notification_settings

Неключові поля залежать лише від потенційних ключів - умова 3НФ виконується


### on_genre_subscription:
**Потенційні ключі:** subscription_id, (subscriber_id, genre_id)
**Неключові поля:** subscription_date, notification_settings

- subscription_id -> subscriber_id
- subscription_id -> genre_id
- subscription_id -> subscription_date
- subscription_id -> notification_settings
- (subscriber_id, genre_id) -> subscription_id
- (subscriber_id, genre_id) -> subscription_date
- (subscriber_id, genre_id) -> notification_settings

Неключові поля залежать лише від потенційних ключів - умова 3НФ виконується

### 3NF - true

### BCNF

Таблиця перебуває в BCNF, якщо вона в 3НФ і для кожної нетривіальної функціональної залежності X -> Y детермінант X є суперключем

Перевірка:
- У всіх 13 таблицях ліва частина кожної функціональної залежності (див. перевірку 3НФ) є потенційним ключем.
- Жоден неключовий атрибут не визначає інший атрибут або частину складеного ключа.

### BCNF - true