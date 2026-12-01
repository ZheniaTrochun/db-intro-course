SELECT COUNT(*) AS total_users
FROM users;
# виводить середню довжину поля "content" із
# таблиці revisions
SELECT AVG(LENGTH(revision.content))
AS average_revision_length
FROM revisions;

# виводить кількість статтей у німецькій мові
SELECT COUNT(*) AS german_article_count
FROM articles
WHERE articles.language = 'German'
GROUP BY articles.language;