## SELECT запити:


Книги, які написані раніше 2025 року
```
SELECT isbm, publication_date, pages, language
FROM book_metadata
WHERE publication_date < '2025-01-01 00:00:00';
```

Користувачі без аватарки
```
SELECT id, name, surname
FROM user_profile
WHERE avatar_image_url IS NULL;
```

Відгуки, де текст довше 25 симвоолів
```
SELECT user_id, book_isbn, text, rating, type, status
FROM rate
WHERE CHAR_LENGTH(text) > 25;
```


## INSERT запити:

Користувач 
```

```

Книга
```

```

Авторствоо книги за створеним користувачем
```

```

## UPDATE запити:

Оновити статус рецензії з pending на rejected
```

```

Оновити назву книги
```

```

Додати номер телефону користувачу
```

```

## DELETE запити:

Видалити книгу
```

```

Видалити підписку користувача на жанр
```

```

Прибрати книгу з полиці
```

```