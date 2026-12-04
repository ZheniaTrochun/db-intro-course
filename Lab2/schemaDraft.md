### Коректні типи даних:
- str -> VARCHAR(n), TEXT
- int -> INTEGER
- timestamp -> TIMESTAMP

### Checks:

- user_subscription: next_pay >= subscription_date OR next_pay IS NULL 
- book_metadata: pages > 0
- genre: parent_genre_id <> id OR parent_genre_id IS NULL
- rate: rating BETWEEN 1 AND 5
- rate: rating IS NOT NULL OR text IS NOT NULL
- on_user_subscription: subscrider_id <>  subscribed_on_id

### Defaults
- **users, genre, shelf, rate, book_author, book_on_shelf, book_genre, on_user_subscription, on_genre_subscription**: `id`'s - gen_random_uuid()
- **book**: `status` - draft, `subscription_level` - guest
- **book_metadata**: `language` - uk
- **on_user_subscription:** `subscription_date` - CURRENT_TIMESTAMP
- **on_genre_subscription:** `subscription_date` - CURRENT_TIMESTAMP, `notification_settings`` - all