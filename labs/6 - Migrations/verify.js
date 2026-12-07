const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
    await prisma.reminders.create({
        data: {
            homework_id: 1,
            remind_at: new Date('2026-11-08T18:00:00')
        }
    });

    const homeworks = await prisma.homeworks.findMany({
        include: { reminders: true }
    });
    console.log(homeworks);
}

main();
