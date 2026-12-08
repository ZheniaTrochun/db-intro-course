import "dotenv/config";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "./generated/prisma/client.ts";

const adapter = new PrismaPg({
    connectionString: process.env.DATABASE_URL!
});

const prisma = new PrismaClient({ adapter });

async function main() {
    const review = await prisma.restaurantreview.create({
        data: {
            customerid: 1,
            restaurantid: 1,
            rating: 5,
            comment: "Test review from Prisma Client"
        }
    });

    console.log("Added review:");
    console.log(review);

    const savedReview = await prisma.restaurantreview.findUnique({
        where: {
            reviewid: review.reviewid
        }
    });

    console.log("Retrieved review:");
    console.log(savedReview);
}

main()
    .catch(console.error)
    .finally(async () => {
        await prisma.$disconnect();
    });