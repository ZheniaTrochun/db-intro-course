const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

async function main() {
  const note = await prisma.battle_notes.create({
    data: {
      battle_id: 1,
      author_tag: 'GER',
      note_text: 'Urban encirclement completed; high infantry equipment losses in Kyiv sector.',
    },
  });
  console.log('Created battle note:', note);

  const updatedEquipment = await prisma.equipment_types.update({
    where: { name: 'Anti-Tank Gun I' },
    data: { is_obsolete: true },
  });
  console.log('Updated equipment:', {
    equipment_id: updatedEquipment.equipment_id,
    name: updatedEquipment.name,
    is_obsolete: updatedEquipment.is_obsolete,
  });

  const battleWithNotes = await prisma.battles.findUnique({
    where: { battle_id: 1 },
    select: {
      battle_id: true,
      outcome: true,
      friendly_manpower_lost: true,
      provinces: {
        select: {
          name: true,
          terrain_type: true,
        },
      },
      battle_notes: {
        select: {
          note_id: true,
          author_tag: true,
          note_text: true,
        },
      },
    },
  });
  console.log('Battle with notes and province:', JSON.stringify(battleWithNotes, null, 2));

  const obsoleteItems = await prisma.equipment_types.findMany({
    where: { is_obsolete: true },
    select: { equipment_id: true, name: true, category: true, is_obsolete: true },
  });
  console.log('Obsolete equipment:', obsoleteItems);
}

main()
  .catch((err) => {
    console.error(err);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
