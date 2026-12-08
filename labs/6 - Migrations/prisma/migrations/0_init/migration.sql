-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "characters" (
    "character_id" SERIAL NOT NULL,
    "character_name" VARCHAR(50) NOT NULL,
    "character_description" TEXT,

    CONSTRAINT "characters_pkey" PRIMARY KEY ("character_id")
);

-- CreateTable
CREATE TABLE "charactervoicecast" (
    "title_id" INTEGER NOT NULL,
    "character_id" INTEGER NOT NULL,
    "person_id" INTEGER NOT NULL,
    "language" VARCHAR(30) NOT NULL DEFAULT 'Japanese',

    CONSTRAINT "charactervoicecast_pkey" PRIMARY KEY ("title_id","character_id","person_id")
);

-- CreateTable
CREATE TABLE "genre" (
    "genre_id" SERIAL NOT NULL,
    "genre_name" VARCHAR(50) NOT NULL,

    CONSTRAINT "genre_pkey" PRIMARY KEY ("genre_id")
);

-- CreateTable
CREATE TABLE "mediacharacters" (
    "title_id" INTEGER NOT NULL,
    "character_id" INTEGER NOT NULL,
    "character_role" VARCHAR(20) NOT NULL DEFAULT 'Main',

    CONSTRAINT "mediacharacters_pkey" PRIMARY KEY ("title_id","character_id")
);

-- CreateTable
CREATE TABLE "mediagenre" (
    "title_id" INTEGER NOT NULL,
    "genre_id" INTEGER NOT NULL,

    CONSTRAINT "mediagenre_pkey" PRIMARY KEY ("title_id","genre_id")
);

-- CreateTable
CREATE TABLE "mediaitem" (
    "title_id" SERIAL NOT NULL,
    "title_name" VARCHAR(200) NOT NULL,
    "type_id" INTEGER NOT NULL,
    "release_date" DATE,
    "status_id" INTEGER NOT NULL,
    "score" DECIMAL(4,2),
    "synopsis" TEXT,

    CONSTRAINT "mediaitem_pkey" PRIMARY KEY ("title_id")
);

-- CreateTable
CREATE TABLE "mediastaff" (
    "title_id" INTEGER NOT NULL,
    "person_id" INTEGER NOT NULL,
    "role_id" INTEGER NOT NULL,

    CONSTRAINT "mediastaff_pkey" PRIMARY KEY ("title_id","person_id","role_id")
);

-- CreateTable
CREATE TABLE "mediastatus" (
    "status_id" SERIAL NOT NULL,
    "status_name" VARCHAR(30) NOT NULL,

    CONSTRAINT "mediastatus_pkey" PRIMARY KEY ("status_id")
);

-- CreateTable
CREATE TABLE "mediastudio" (
    "title_id" INTEGER NOT NULL,
    "studio_id" INTEGER NOT NULL,

    CONSTRAINT "mediastudio_pkey" PRIMARY KEY ("title_id","studio_id")
);

-- CreateTable
CREATE TABLE "mediatype" (
    "type_id" SERIAL NOT NULL,
    "type_name" VARCHAR(30) NOT NULL,

    CONSTRAINT "mediatype_pkey" PRIMARY KEY ("type_id")
);

-- CreateTable
CREATE TABLE "person" (
    "person_id" SERIAL NOT NULL,
    "full_name" VARCHAR(50) NOT NULL,
    "birth_date" DATE,
    "biography" TEXT,

    CONSTRAINT "person_pkey" PRIMARY KEY ("person_id")
);

-- CreateTable
CREATE TABLE "staffrole" (
    "role_id" SERIAL NOT NULL,
    "role_name" VARCHAR(100) NOT NULL,

    CONSTRAINT "staffrole_pkey" PRIMARY KEY ("role_id")
);

-- CreateTable
CREATE TABLE "studio" (
    "studio_id" SERIAL NOT NULL,
    "studio_name" VARCHAR(50) NOT NULL,
    "establishment_date" DATE,

    CONSTRAINT "studio_pkey" PRIMARY KEY ("studio_id")
);

-- CreateTable
CREATE TABLE "userdata" (
    "user_id" SERIAL NOT NULL,
    "user_name" VARCHAR(50) NOT NULL,
    "user_description" TEXT DEFAULT 'No bio provided',

    CONSTRAINT "userdata_pkey" PRIMARY KEY ("user_id")
);

-- CreateTable
CREATE TABLE "usermediastats" (
    "user_id" INTEGER NOT NULL,
    "title_id" INTEGER NOT NULL,
    "user_score" INTEGER,
    "status_id" INTEGER NOT NULL,

    CONSTRAINT "usermediastats_pkey" PRIMARY KEY ("user_id","title_id")
);

-- CreateTable
CREATE TABLE "watchstatus" (
    "status_id" SERIAL NOT NULL,
    "status_name" VARCHAR(30) NOT NULL,

    CONSTRAINT "watchstatus_pkey" PRIMARY KEY ("status_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "genre_genre_name_key" ON "genre"("genre_name");

-- CreateIndex
CREATE UNIQUE INDEX "mediastatus_status_name_key" ON "mediastatus"("status_name");

-- CreateIndex
CREATE UNIQUE INDEX "mediatype_type_name_key" ON "mediatype"("type_name");

-- CreateIndex
CREATE UNIQUE INDEX "staffrole_role_name_key" ON "staffrole"("role_name");

-- CreateIndex
CREATE UNIQUE INDEX "studio_studio_name_key" ON "studio"("studio_name");

-- CreateIndex
CREATE UNIQUE INDEX "userdata_user_name_key" ON "userdata"("user_name");

-- CreateIndex
CREATE UNIQUE INDEX "watchstatus_status_name_key" ON "watchstatus"("status_name");

-- AddForeignKey
ALTER TABLE "charactervoicecast" ADD CONSTRAINT "charactervoicecast_person_id_fkey" FOREIGN KEY ("person_id") REFERENCES "person"("person_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "charactervoicecast" ADD CONSTRAINT "fk_media_characters" FOREIGN KEY ("title_id", "character_id") REFERENCES "mediacharacters"("title_id", "character_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "mediacharacters" ADD CONSTRAINT "mediacharacters_character_id_fkey" FOREIGN KEY ("character_id") REFERENCES "characters"("character_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "mediacharacters" ADD CONSTRAINT "mediacharacters_title_id_fkey" FOREIGN KEY ("title_id") REFERENCES "mediaitem"("title_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "mediagenre" ADD CONSTRAINT "mediagenre_genre_id_fkey" FOREIGN KEY ("genre_id") REFERENCES "genre"("genre_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "mediagenre" ADD CONSTRAINT "mediagenre_title_id_fkey" FOREIGN KEY ("title_id") REFERENCES "mediaitem"("title_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "mediaitem" ADD CONSTRAINT "mediaitem_status_id_fkey" FOREIGN KEY ("status_id") REFERENCES "mediastatus"("status_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "mediaitem" ADD CONSTRAINT "mediaitem_type_id_fkey" FOREIGN KEY ("type_id") REFERENCES "mediatype"("type_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "mediastaff" ADD CONSTRAINT "mediastaff_person_id_fkey" FOREIGN KEY ("person_id") REFERENCES "person"("person_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "mediastaff" ADD CONSTRAINT "mediastaff_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "staffrole"("role_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "mediastaff" ADD CONSTRAINT "mediastaff_title_id_fkey" FOREIGN KEY ("title_id") REFERENCES "mediaitem"("title_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "mediastudio" ADD CONSTRAINT "mediastudio_studio_id_fkey" FOREIGN KEY ("studio_id") REFERENCES "studio"("studio_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "mediastudio" ADD CONSTRAINT "mediastudio_title_id_fkey" FOREIGN KEY ("title_id") REFERENCES "mediaitem"("title_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "usermediastats" ADD CONSTRAINT "usermediastats_status_id_fkey" FOREIGN KEY ("status_id") REFERENCES "watchstatus"("status_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "usermediastats" ADD CONSTRAINT "usermediastats_title_id_fkey" FOREIGN KEY ("title_id") REFERENCES "mediaitem"("title_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "usermediastats" ADD CONSTRAINT "usermediastats_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "userdata"("user_id") ON DELETE CASCADE ON UPDATE NO ACTION;
