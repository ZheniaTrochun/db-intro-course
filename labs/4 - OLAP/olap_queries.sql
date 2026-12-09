SELECT COUNT(*) AS users_count,
       MIN(created_at) AS first_registration,
       MAX(created_at) AS last_registration
FROM users;

SELECT COUNT(*) AS messages_count,
       COUNT(DISTINCT sender_id) AS active_senders,
       MIN(sent_at) AS first_message,
       MAX(sent_at) AS last_message
FROM messages;

SELECT type, COUNT(*) AS conversations_count
FROM conversations
GROUP BY type
ORDER BY type;

SELECT c.conversation_id, c.title, c.type, COUNT(cp.user_id) AS participants_count
FROM conversations c
JOIN conversation_participants cp USING (conversation_id)
GROUP BY c.conversation_id, c.title, c.type
HAVING COUNT(cp.user_id) >= 2
ORDER BY participants_count DESC, c.title;

SELECT c.conversation_id, c.title, COUNT(m.message_id) AS messages_count,
       COUNT(DISTINCT m.sender_id) AS authors_count
FROM conversations c
JOIN messages m USING (conversation_id)
GROUP BY c.conversation_id, c.title
ORDER BY messages_count DESC;

SELECT c.conversation_id, c.title, COUNT(m.message_id) AS messages_count
FROM conversations c
LEFT JOIN messages m USING (conversation_id)
GROUP BY c.conversation_id, c.title
ORDER BY messages_count, c.title;

SELECT a.attachment_id, a.file_name, m.message_id, m.conversation_id
FROM messages m
RIGHT JOIN attachments a USING (message_id)
ORDER BY a.file_name;

SELECT c.conversation_id, c.title, COUNT(m.message_id) AS messages_count
FROM conversations c
LEFT JOIN messages m USING (conversation_id)
GROUP BY c.conversation_id, c.title
HAVING COUNT(m.message_id) > (
    SELECT AVG(message_count)
    FROM (
        SELECT COUNT(*) AS message_count
        FROM conversations c2
        LEFT JOIN messages m2 USING (conversation_id)
        GROUP BY c2.conversation_id
    ) AS per_conversation
)
ORDER BY messages_count DESC;

SELECT u.user_id, u.username, COUNT(m.message_id) AS messages_sent
FROM users u
JOIN messages m ON m.sender_id = u.user_id
GROUP BY u.user_id, u.username
HAVING COUNT(m.message_id) > (
    SELECT AVG(messages_per_user)
    FROM (
        SELECT COUNT(*) AS messages_per_user
        FROM messages
        GROUP BY sender_id
    ) AS sender_totals
)
ORDER BY messages_sent DESC;

SELECT u.user_id, u.username
FROM users u
WHERE NOT EXISTS (
    SELECT 1
    FROM messages m
    JOIN attachments a ON a.message_id = m.message_id
    WHERE m.sender_id = u.user_id
)
ORDER BY u.username;

SELECT c.conversation_id, c.title,
       COUNT(a.attachment_id) AS attachments_count,
       COALESCE(SUM(a.size_bytes), 0) AS total_size_bytes,
       AVG(a.size_bytes) AS average_size_bytes
FROM conversations c
LEFT JOIN messages m USING (conversation_id)
LEFT JOIN attachments a USING (message_id)
GROUP BY c.conversation_id, c.title
ORDER BY total_size_bytes DESC;
