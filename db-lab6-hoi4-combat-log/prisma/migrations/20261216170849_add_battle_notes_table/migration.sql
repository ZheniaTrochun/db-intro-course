-- CreateTable
CREATE TABLE "battle_notes" (
    "note_id" SERIAL NOT NULL,
    "battle_id" INTEGER NOT NULL,
    "author_tag" VARCHAR(3) NOT NULL,
    "note_text" TEXT NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "battle_notes_pkey" PRIMARY KEY ("note_id")
);

-- AddForeignKey
ALTER TABLE "battle_notes" ADD CONSTRAINT "battle_notes_battle_id_fkey" FOREIGN KEY ("battle_id") REFERENCES "battles"("battle_id") ON DELETE CASCADE ON UPDATE NO ACTION;
