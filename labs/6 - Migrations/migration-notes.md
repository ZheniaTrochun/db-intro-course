# Лабораторна робота 6 — міграції PostgreSQL / Prisma

## Налаштування та запуск

Папка містить нормалізовану схему месенджера та повний ланцюжок для нової порожньої навчальної БД. Файл `.env` локальний і не додається до Git; `.env.example` містить лише шаблон URL. Проєкт використовує Prisma 7.10.1: `prisma.config.ts` читає `DATABASE_URL`, а клієнт підключається через PostgreSQL adapter. Команди виконувати з `labs/6 - Migrations/`:

```sh
npm install
```

Скопіюйте `.env.example` у `.env` та вкажіть адресу вашої PostgreSQL бази, після чого:

```sh
npm run validate
npm run migrate
npm run generate
npm run verify
```

`verify-prisma.js` вставляє тестового користувача, розмову, повідомлення з `edited_at` і реакцію; потім читає повідомлення разом із реакціями та вкладеннями і друкує JSON. Повторні запуски додають окремий тестовий набір рядків.

Початкова міграція створює базові таблиці. **Не застосовуйте її до бази з уже створеною схемою** лабораторної 3/5: спочатку порівняйте схему, потім виконуйте baseline через `prisma migrate resolve` лише якщо вона точно відповідає початковій міграції.

## Історія змін

| Міграція | До -> після | Перевірка |
|---|---|---|
| `202612080000_initial_schema` | Порожня БД -> `users`, `conversations`, `conversation_participants`, `messages`, `attachments` та індекси. | `SELECT count(*) FROM messages;` |
| `202612080001_add_message_edited_at` | `messages` мала `sent_at`; додано nullable `edited_at`, старі записи залишаються валідними. | `SELECT message_id, sent_at, edited_at FROM messages LIMIT 10;` |
| `202612080002_add_message_reactions` | Повідомлення не мали реакцій; додано `reactions` з FK на повідомлення й автора та PK `(message_id, user_id, reaction_type)`. Типи задаються текстом: `like`, `love`, `laugh`, `surprise`, `sad`, `angry`. | `SELECT message_id, user_id, reaction_type FROM reactions;` |
| `202612080003_add_attachment_lookup` | Створено `attachment_types`, скопійовано туди наявні MIME-типи, додано й заповнено `attachments.attachment_type_id` та FK. Старе поле тимчасово лишилося для контрольованого переходу. | `SELECT count(*) FROM attachments a LEFT JOIN attachment_types t USING (attachment_type_id) WHERE t.attachment_type_id IS NULL;` |
| `202612080004_drop_legacy_mime_type` | Після перенесення даних видалено старий `attachments.mime_type`; тип вкладення тепер задається FK `attachment_type_id`. | `SELECT a.file_name, t.mime_type FROM attachments a JOIN attachment_types t USING (attachment_type_id);` |

## Зміни моделей до/після

До міграції `add_message_edited_at` модель `Message` мала `sentAt DateTime @default(now()) @map("sent_at")`. Після неї додано nullable поле:

```prisma
editedAt DateTime? @map("edited_at") @db.Timestamptz(6)
```

До `add_message_reactions` модель `Message` не мала зв'язку з реакціями. Після неї додано `reactions Reaction[]` та модель:

```prisma
model Reaction {
  messageId    String   @map("message_id") @db.Uuid
  userId       String   @map("user_id") @db.Uuid
  reactionType String   @map("reaction_type")
  createdAt    DateTime @default(now()) @map("created_at") @db.Timestamptz(6)
  message      Message  @relation(fields: [messageId], references: [messageId], onDelete: Cascade)
  user         User     @relation(fields: [userId], references: [userId], onDelete: Cascade)

  @@id([messageId, userId, reactionType])
  @@map("reactions")
}
```

До `add_attachment_lookup` MIME-тип зберігався лише в `attachments`. Перша міграція переходу створює довідник, переносить наявні MIME-типи та додає `attachment_type_id` із зовнішнім ключем. Наступна міграція окремо видаляє застарілий `mime_type`. Після переходу модель `Attachment` містить `attachmentTypeId` та зв'язок `type AttachmentType` замість текстового `mimeType`.

## Перевірка цілісності та клієнта

Prisma веде журнал застосованих міграцій у `_prisma_migrations`. Для перевірки зв'язку з довідником виконайте:

```sql
SELECT COUNT(*) AS orphaned_attachments
FROM attachments a
LEFT JOIN attachment_types t ON t.attachment_type_id = a.attachment_type_id
WHERE t.attachment_type_id IS NULL;
```

Очікується `orphaned_attachments = 0`. Успішний `npm run verify` додатково підтверджує вставлення рядків та читання зв'язаних `reactions`, `attachments` і MIME-довідника через Prisma Client; результат виводиться у JSON.

### Фактичний результат перевірки

На тимчасовому PostgreSQL у Docker виконано `npm run validate`, `npm run migrate`, `npm run generate`, `npm run verify` та `prisma migrate status`. Усі п'ять міграцій застосувалися, а статус повідомив `Database schema is up to date!`. Клієнт повернув вставлене повідомлення з `editedAt`, реакцією та вкладенням типу `text/plain`:

```json
{
  "content": "Prisma migrations and client are working.",
  "editedAt": "2026-12-09T18:59:11.179Z",
  "reactions": [{ "reactionType": "like" }],
  "attachments": [{
    "attachmentId": "185e4882-4ed1-49bd-bde6-8b79a767cf22",
    "fileName": "prisma-verification.txt",
    "type": { "mimeType": "text/plain" }
  }]
}
```
