# Лабораторна робота №6: Міграції схеми бази даних (Prisma ORM)

* **Виконали:** Матвіїв Ростислав, Фалінський Костянтин (група ІМ-55)
* **Стек:** PostgreSQL (Docker Compose, `localhost:5432`, БД `game_platform_lab6`), Node.js `v24.14.0`, Prisma ORM `v6.19.3`
* **Робоча гілка та директорія:** `lab6` / `labs/6 - Migrations/lab6/`

---

## 1. Вихідна схема та фіксація базового стану (`0_init`)

За основу взято нормалізовану до 3НФ схему ігрової платформи з ЛР №5 (9 таблиць: `server`, `player`, `item_class`, `item`, `characteristic`, `item_characteristic`, `player_inventory`, `match`, `match_player`) разом із початковими тестовими даними.

Етапи підготовки проєкту:
1. Ініціалізовано Node.js-проєкт, встановлено `prisma@6` та `@prisma/client@6`, налаштовано `.env` та `.gitignore` (виключено `node_modules/`).
2. Проведено інтроспекцію існуючої БД командою `npx prisma db pull`, після чого у `prisma/schema.prisma` вказано генератор `provider = "prisma-client-js"` для сумісності з `@prisma/client` у Node.js.
3. Щоб не скидати наявні тестові дані ЛР №5 при першому запуску міграцій, виконано **baseline** поточної схеми в міграцію `0_init`:
   ```bash
   npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script > prisma/migrations/0_init/migration.sql
   npx prisma migrate resolve --applied 0_init
   ```

---

## 2. Історія виконаних міграцій

Усі зміни схеми виконано послідовно через `prisma/schema.prisma` та збережено в каталозі `prisma/migrations/`. Файли вже застосованих міграцій вручну не змінювалися.

### Міграція 1 — Додавання таблиці `item_review`
* **Каталог:** `20261208224157_add_item_review_table`
* **Мета:** додати можливість гравцям залишати оцінки та текстові відгуки на ігрові предмети.
* **Зміни в `schema.prisma`:** створено модель `item_review` із зовнішніми ключами на `item` (`fk_review_item`) та `player` (`fk_review_player`) з `onDelete: Cascade`, а також додано зворотні зв'язки `item_review item_review[]` у моделях `item` і `player`.
* **Згенерований SQL:**
  ```sql
  -- CreateTable
  CREATE TABLE "item_review" (
      "review_id" SERIAL NOT NULL,
      "item_id" INTEGER NOT NULL,
      "player_id" INTEGER NOT NULL,
      "rating" INTEGER NOT NULL,
      "comment" TEXT,
      "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

      CONSTRAINT "item_review_pkey" PRIMARY KEY ("review_id")
  );

  -- AddForeignKey
  ALTER TABLE "item_review" ADD CONSTRAINT "fk_review_item" FOREIGN KEY ("item_id") REFERENCES "item"("item_id") ON DELETE CASCADE ON UPDATE CASCADE;

  -- AddForeignKey
  ALTER TABLE "item_review" ADD CONSTRAINT "fk_review_player" FOREIGN KEY ("player_id") REFERENCES "player"("player_id") ON DELETE CASCADE ON UPDATE CASCADE;
  ```

### Міграція 2 — Додавання поля `is_active` до таблиці `player`
* **Каталог:** `20261210070805_add_player_is_active`
* **Мета:** підтримати статус активності акаунта гравця (для м'якої деактивації / блокування без фізичного видалення запису та історії матчів).
* **Зміни в `schema.prisma` (у моделі `player`):**
  ```prisma
  // До: поле відсутнє
  // Після:
  is_active Boolean @default(true)
  ```
* **Особливість безпеки міграції:** оскільки таблиця `player` вже містить записи, задано значення за замовчуванням `DEFAULT true`. Це дозволяє безпечно додати `NOT NULL`-стовпець без помилок і без втрати існуючих даних.
* **Згенерований SQL:**
  ```sql
  -- AlterTable
  ALTER TABLE "player" ADD COLUMN     "is_active" BOOLEAN NOT NULL DEFAULT true;
  ```

### Міграція 3 — Видалення поля `acquired_date` з таблиці `player_inventory`
* **Каталог:** `20261210072828_drop_inventory_acquired_date`
* **Мета:** спростити модель інвентарю, прибравши надлишковий атрибут дати отримання предмета (який не використовується в бізнес-логіці агрегованого інвентарю зі стеками предметів `quantity`).
* **Зміни в `schema.prisma` (у моделі `player_inventory`):**
  ```prisma
  // До:
  acquired_date DateTime @default(dbgenerated("CURRENT_DATE")) @db.Date

  // Після: поле видалено
  ```
* **Згенерований SQL:**
  ```sql
  /*
    Warnings:

    - You are about to drop the column `acquired_date` on the `player_inventory` table. All the data in the column will be lost.

  */
  -- AlterTable
  ALTER TABLE "player_inventory" DROP COLUMN "acquired_date";
  ```

---

## 3. Перевірка роботи оновленої схеми

Для перевірки всіх трьох міграцій і збереження даних ЛР №5 створено та запущено скрипт `test.js` (`node --env-file=.env test.js`), який через `@prisma/client`:
1. Отримує активних гравців за новим полем `is_active: true` (Міграція 2).
2. Створює тестовий відгук у новій таблиці `item_review` зі зв'язками `player` та `item` (Міграція 1).
3. Зчитує записи інвентарю `player_inventory`, підтверджуючи відсутність поля `acquired_date` та цілісність наявних даних (Міграція 3).

**Фрагмент результату виконання `node --env-file=.env test.js`:**

```text
=== Active players (Migration 2: player.is_active) ===
┌─────────┬───────────┬────────────────┬───────┬───────────┐
│ (index) │ player_id │ nickname       │ level │ is_active │
├─────────┼───────────┼────────────────┼───────┼───────────┤
│ 0       │ 1         │ 'Rostislav77'  │ 25    │ true      │
│ 1       │ 2         │ 'DianaStar'    │ 22    │ true      │
│ 2       │ 3         │ 'AlexVanguard' │ 15    │ true      │
└─────────┴───────────┴────────────────┴───────┴───────────┘

=== Created item_review (Migration 1) ===
{
  review_id: 1,
  item_id: 1,
  player_id: 1,
  rating: 5,
  comment: 'Отличный предмет, проверка миграции 1 через Prisma Client',
  created_at: 2026-12-10T07:33:31.747Z,
  player: { nickname: 'Rostislav77' },
  item: { name: 'Napoli' }
}

=== Player inventory without acquired_date (Migration 3) ===
[
  {
    player_id: 1,
    item_id: 1,
    quantity: 1,
    item_level: 10,
    player: { nickname: 'Rostislav77' },
    item: { name: 'Napoli' }
  },
  {
    player_id: 1,
    item_id: 5,
    quantity: 450,
    item_level: null,
    player: { nickname: 'Rostislav77' },
    item: { name: 'Steel_Ingot' }
  },
  {
    player_id: 2,
    item_id: 3,
    quantity: 1,
    item_level: 10,
    player: { nickname: 'DianaStar' },
    item: { name: 'Conde' }
  }
]
```

У системній таблиці `_prisma_migrations` зафіксовано всі 4 послідовні записи (`0_init` та 3 прикладні міграції), статус схеми підтверджено командою `npx prisma migrate status` (`Database schema is up to date!`).

---

## 4. Висновки та командна робота

* Роботу організовано в окремій гілці `lab6`: базова інтроспекція, `0_init`, Міграція 1 (`item_review`), Міграція 3 (`drop acquired_date`), тестування та звіт виконані Ростиславом; Міграція 2 (`player.is_active`) створена та додана в гілку Костянтином.
* Під час синхронізації між учасниками для застосування чужих міграцій поверх локальної БД використано `npx prisma migrate deploy` (яка лише накатує нові SQL-файли без скидання бази), тоді як для генерації нових міграцій — `npx prisma migrate dev`.
* Усі тестові дані з ЛР №5 збережено, а історія змін схеми повністю відтворювана на чистій базі даних.