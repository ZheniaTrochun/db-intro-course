# mirgation :

## 20261205204044_add_property_review (додання нової моделі що відображала б рейтинг нерухомості сформований орендаторами)

### shema.prisma:

-було:

```
model property {
  property_id      Int               @id @default(autoincrement())
  owner_id         Int
  city             String            @db.VarChar(50)
  street           String            @db.VarChar(80)
  building_number  String            @db.VarChar(15)
  apartment_number String?           @db.VarChar(15)
  application      application[]
  lease_agreement  lease_agreement[]
  property_owner   property_owner    @relation(fields: [owner_id], references: [owner_id], onDelete: NoAction, onUpdate: NoAction)
}
```

стало:

Додання самої таблиці

```
model property_review {
  review_id   Int      @id @default(autoincrement())
  property_id Int
  tenant_id   Int
  rating      Int      @db.SmallInt // 1..5, CHECK додається в міграції
  comment     String?
  created_at  DateTime @default(now()) @db.Timestamptz(6)
  property    property @relation(fields: [property_id], references: [property_id], onDelete: Cascade, onUpdate: NoAction)
  tenant      tenant   @relation(fields: [tenant_id], references: [tenant_id], onDelete: Cascade, onUpdate: NoAction)

  @@unique([property_id, tenant_id], map: "uq_review_property_tenant")
}
```

додання залежності між рейтингом та самою нерухомістю

```
model property {
  property_id      Int               @id @default(autoincrement())
  owner_id         Int
  city             String            @db.VarChar(50)
  street           String            @db.VarChar(80)
  building_number  String            @db.VarChar(15)
  apartment_number String?           @db.VarChar(15)
  application      application[]
  lease_agreement  lease_agreement[]
  property_review  property_review[]
  property_owner   property_owner    @relation(fields: [owner_id], references: [owner_id], onDelete: NoAction, onUpdate: NoAction)
}
```

### migration.sql:

```
CREATE TABLE "property_review" (
    "review_id" SERIAL NOT NULL,
    "property_id" INTEGER NOT NULL,
    "tenant_id" INTEGER NOT NULL,
    "rating" SMALLINT NOT NULL,
    "comment" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "property_review_pkey" PRIMARY KEY ("review_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "uq_review_property_tenant" ON "property_review"("property_id", "tenant_id");

-- AddForeignKey
ALTER TABLE "property_review" ADD CONSTRAINT "property_review_property_id_fkey" FOREIGN KEY ("property_id") REFERENCES "property"("property_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "property_review" ADD CONSTRAINT "property_review_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenant"("tenant_id") ON DELETE CASCADE ON UPDATE NO ACTION;

```

## 20261206120050_add_area_sq_m (додання нового параметру до таблиці нерухомості - квадратна площа нерухомості)

### shema.prisma:

було:

```
model property {
  property_id      Int               @id @default(autoincrement())
  owner_id         Int
  city             String            @db.VarChar(50)
  street           String            @db.VarChar(80)
  building_number  String            @db.VarChar(15)
  apartment_number String?           @db.VarChar(15)
  application      application[]
  lease_agreement  lease_agreement[]
  property_review  property_review[]
  property_owner   property_owner    @relation(fields: [owner_id], references: [owner_id], onDelete: NoAction, onUpdate: NoAction)
}
```

стало:

```
model property {
  property_id      Int               @id @default(autoincrement())
  owner_id         Int
  city             String            @db.VarChar(50)
  street           String            @db.VarChar(80)
  building_number  String            @db.VarChar(15)
  apartment_number String?           @db.VarChar(15)
  area_sq_m        Float
  application      application[]
  lease_agreement  lease_agreement[]
  property_review  property_review[]
  property_owner   property_owner    @relation(fields: [owner_id], references: [owner_id], onDelete: NoAction, onUpdate: NoAction)
}
```

### migration.sql:

```
ALTER TABLE "property" ADD COLUMN     "area_sq_m" DOUBLE PRECISION NOT NULL;

ALTER TABLE "property" ADD CONSTRAINT "chk_property_area_positive" CHECK ("area_sq_m" > 0);
```

## ()

### shema.prisma:

було:

```
model realtor {
  realtor_id      Int               @id @default(autoincrement())
  last_name       String            @db.VarChar(40)
  first_name      String            @db.VarChar(40)
  middle_name     String?           @db.VarChar(40)
  phone_number    String            @unique @db.VarChar(20)
  commission_rate Decimal           @db.Decimal(5, 2)
  lease_agreement lease_agreement[]
}
```

стало:

```
realtor_id      Int               @id @default(autoincrement())
  last_name       String            @db.VarChar(40)
  first_name      String            @db.VarChar(40)
  phone_number    String            @unique @db.VarChar(20)
  commission_rate Decimal           @db.Decimal(5, 2)
  lease_agreement lease_agreement[]
```

### migration.sql:

```
ALTER TABLE "realtor" DROP COLUMN "middle_name";
```

## risma.studio:

![alt text](image.png)
![alt text](<Знімок екрана 2026-12-10 082603.png>) ![alt text](<Знімок екрана 2026-12-10 082609.png>) ![alt text](<Знімок екрана 2026-12-10 082617.png>)
