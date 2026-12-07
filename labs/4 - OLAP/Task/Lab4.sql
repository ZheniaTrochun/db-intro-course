SELECT COUNT(*) AS total_users
FROM users;

SELECT AVG(LENGTH(revisions.content))
AS average_revision_length
FROM revisions;

SELECT MAX(LENGTH(revisions.content))
AS max_content_length
FROM revisions;

SELECT MAX(article_category.category) AS most_frequent_category
FROM article_category;

SELECT language, COUNT(*) AS article_count
FROM articles
GROUP BY language;

--

SELECT * FROM revisions;

SELECT articles.id, articles.name,
COUNT(revisions.relative_id) AS revision_count
FROM articles
JOIN revisions ON articles.id = revisions.article_id
GROUP BY articles.id
ORDER BY articles.id ASC;

--

SELECT * FROM article_category
RIGHT JOIN articles ON articles.id = article_category.article_id;

SELECT articles.id, articles.name,
COUNT(article_category.category) AS category_count
FROM articles
LEFT JOIN article_category ON articles.id = article_category.article_id
GROUP BY articles.id
ORDER BY articles.id ASC;

-- підзапити --

SELECT articles.id, articles.name,
COUNT(article_category.category) AS category_count
FROM articles
LEFT JOIN article_category ON articles.id = article_category.article_id
WHERE articles.id > 1
GROUP BY articles.id
ORDER BY articles.id ASC;

SELECT articles.id, articles.name,
COUNT(article_category.category) AS category_count
FROM articles
LEFT JOIN article_category ON articles.id = article_category.article_id
GROUP BY articles.id
HAVING COUNT(article_category.category) >= 1
ORDER BY articles.id ASC;

SELECT articles.id, articles.name,
COUNT(revisions.relative_id) AS revision_count
FROM articles
JOIN revisions ON articles.id = revisions.article_id
WHERE articles.name NOT LIKE '%i%'
GROUP BY articles.id
ORDER BY articles.id ASC;

-- cross join & full join --

SELECT * FROM languages
CROSS JOIN categories;

SELECT * FROM articles
FULL JOIN article_source ON articles.id = article_source.article_id;

-- 
SELECT article_category.category, COUNT(*) as used_count
FROM article_category
GROUP BY article_category.category
ORDER BY used_count DESC;