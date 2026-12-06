INSERT INTO "users" ("id", "nickname", "email", "pass_hash", "role", "is_verified")
VALUES 
  (
    '11111111-1111-1111-1111-111111111111',
    'max_reader',
    'max.reader@example.com',
    '$2b$10$hashedpasswordexample1',
    'user',
    true
  ),
  (
    '22222222-2222-2222-2222-222222222222',
    'olena_books',
    'olena.books@example.com',
    '$2b$10$hashedpasswordexample2',
    'user',
    false
  );

INSERT INTO "user_profile" ("user_id", "avatar_image_url", "profile_description", "name", "surname")
VALUES 
  (
    '11111111-1111-1111-1111-111111111111',
    'https://example.com/avatars/max.png',
    'Люблю наукову фантастику та технічну літературу',
    'Максим',
    'Коваленко'
  ),
  (
    '22222222-2222-2222-2222-222222222222',
    NULL,
    'Читаю детективи вечорами',
    'Олена',
    'Бондаренко'
  );

INSERT INTO "reading_progress" ("user_id", "book_isbn", "current_page")
SELECT 
  '11111111-1111-1111-1111-111111111111',
  "isbn",
  74
FROM "book"
LIMIT 1;