## 1NF

База даних перебуває в 1НФ, якщо всі атрибути атомарні (неподільні), відсутні масиви чи списки значень в одному полі, а кожна таблиця має первинний ключ

- Кожна з 13 таблиць має чітко визначений первинний ключ
- Кожне поле є неподільним і не має в собі списків чи переліків

### 1NF - true

## 2NF

База даних перебуває в 2НФ, якщо вона в 1НФ і жоден неключовий атрибут не залежить лише від частини будь-якого потенційного ключа:

- З 13 таблиць 8 мають єдиний PK та потенційний ключ (вони не є складеними), тож задовольняють умові 2НФ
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


### book:


### book_metadata:


### genre:


### shelf:


### rate:


### book_author:


### book_on_shelf:


### book_genre:


### on_user_subscription:


### on_genre_subscription:


## BCNF