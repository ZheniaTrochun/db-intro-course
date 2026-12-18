require("dotenv").config();

const { PrismaClient } = require("@prisma/client");
const prisma = new PrismaClient();

async function main() {
    const usersCount = await prisma.users.count();
    const games = await prisma.games.findMany({
        take: 5,
        select: {
            game_id: true,
            title: true,
            is_available: true
        }
    });
    const wishlistCount = await prisma.wishlist.count();

    console.log("Кількість користувачів:", usersCount);
    console.log("Ігри:");

    console.table(games);

    console.log("Кількість записів у списку бажаного:", wishlistCount);
}

main()
    .catch(console.error)
    .finally(() => prisma.$disconnect());
