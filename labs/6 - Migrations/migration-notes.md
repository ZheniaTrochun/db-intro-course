1. Для зберігання оцінок та відгуків користувачів про турніри створено таблицю tournament_review

model tournament_review {
  id            String     @id @default(dbgenerated("gen_random_uuid()")) @db.Uuid
  user_id       String     @db.Uuid
  tournament_id String     @db.Uuid
  rating        Int        @db.SmallInt
  comment       String?    @db.VarChar(300)
  created_at    DateTime   @default(now()) @db.Timestamp(6)
  user          user       @relation(fields: [user_id], references: [id], onDelete: Cascade, onUpdate: NoAction)
  tournament    tournament @relation(fields: [tournament_id], references: [id], onDelete: Cascade, onUpdate: NoAction)

  @@unique([user_id, tournament_id])
}


2. Додано поле deleted_at до таблиці user для soft-delete

model user {
  id            String    @id @default(dbgenerated("gen_random_uuid()")) @db.Uuid
  username      String    @unique @db.VarChar(50)
  email         String    @unique @db.VarChar(255)
  password_hash String    @db.VarChar(255)
  created_at    DateTime  @default(now()) @db.Timestamp(6)
  deleted_at    DateTime? @db.Timestamp(6) // <-- додане поле
}

3. Видалено поле logo_url

model game {
  id           String         @id @default(dbgenerated("gen_random_uuid()")) @db.Uuid
  game_name    String         @unique @db.VarChar(30)
  //logo_url   String?        <-- видалено поле
  game_account game_account[]
  tournament   tournament[]
}

4. Перевірено створення запису в таблиці user за допомогою prisma.user.create

![alt text](user_record_1.png)
![alt text](user_record_2.png)