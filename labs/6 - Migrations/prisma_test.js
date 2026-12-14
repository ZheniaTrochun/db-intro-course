const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
    await prisma.payments.deleteMany({ where: { deal_id: 1 } });

    const updatedCompany = await prisma.companies.update({
        where: { id: 1 },
        data: {
            website: 'https://novaposhta.ua',
            is_vip: true,
        },
    });
    console.log('Оновлена компанія:', updatedCompany);

    const createdPayment = await prisma.payments.create({
        data: {
            deal_id: 1,
            amount: 55000.00,
            payment_method: 'bank_transfer',
        },
    });
    console.log('Створений платіж:', createdPayment);

    const dealDetails = await prisma.deals.findUnique({
        where: { id: 1 },
        include: {
            clients: {
                include: { companies: true },
            },
            deal_products: {
                include: { products: true },
            },
            payments: true,
        },
    });
    console.log('Деталі угоди №1:', JSON.stringify(dealDetails, null, 2));
}

main()
    .catch((err) => {
        console.error(err);
        process.exit(1);
    })
    .finally(async () => {
        await prisma.$disconnect();
    });
