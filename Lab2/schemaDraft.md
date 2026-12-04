### Коректні типи даних:
- str -> VARCHAR(n), TEXT
- int -> INTEGER
- timestamp -> TIMESTAMP

### Checks:

- user_subscription: next_pay >= subscription_date || next_pay == NULL 
- book_metadata: pages > 0
- genre: parent_genre_id != id || parent_genre_id == NULL
- rate: 1 <= rating <= 5
- on_user_subscription: subscrider_id !=  subscribed_on_id

