const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  const createdNote = await prisma.clientNote.create({
    data: {
      content: 'Клієнт підтвердив умови договору.',
      client_id: 1
    }
  });
  console.log('Створена нотатка:', createdNote);

  const clientsWithNotes = await prisma.clients.findMany({
    where: { id: 1 },
    include: { notes: true }
  });
  console.log('Клієнт з нотатками:', JSON.stringify(clientsWithNotes, null, 2));
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });