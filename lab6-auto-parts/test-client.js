require('dotenv').config();
const assert = require('node:assert/strict');
const { PrismaClient } = require('./generated/prisma');
const prisma = new PrismaClient();

async function main() {
    const [connection] = await prisma.$queryRaw`SELECT current_database() AS db`;
    assert.ok(['auto_parts_lab6_recovery', 'auto_parts_lab6_replay'].includes(connection.db),
        'Connect to the Lab 6 test database, not a previous lab');
    console.log('Database:', connection.db);

    const products = await prisma.products.findMany({
        include: { product_details: true },
        orderBy: { product_id: 'asc' }
    });
    assert.equal(products.length, 10);
    assert.ok(products.every(p => p.is_active && p.product_details !== null));
    console.table(products.map(p => ({ id: p.product_id, name: p.name,
        active: p.is_active, description: p.product_details.description })));
    console.log('PASS 1: 10 products with related details');

    // Create, read, update and delete a temporary product in one transaction.
    // If a check fails, PostgreSQL rolls back the transaction.
    await prisma.$transaction(async tx => {
        const item = await tx.products.create({
            data: {
                category_id: 1,
                supplier_id: 1,
                name: 'Lab 6 test filter',
                sku: 'LAB6-TEST',
                price: 450,
                stock_quantity: 3,
                product_details: { create: { description: 'Temporary test description' } }
            },
            include: { product_details: true }
        });
        assert.equal(item.is_active, true);
        assert.equal(item.product_details.description, 'Temporary test description');
        console.log('PASS 2: product and details created; default active = true');

        const found = await tx.products.findUnique({
            where: { product_id: item.product_id },
            include: { product_details: true }
        });
        assert.equal(found.product_details.description, 'Temporary test description');
        console.log('PASS 3: related description retrieved');

        const updated = await tx.products.update({
            where: { product_id: item.product_id },
            data: { is_active: false }
        });
        assert.equal(updated.is_active, false);
        console.log('PASS 4: product hidden from active catalogue');

        await tx.products.delete({ where: { product_id: item.product_id } });
        assert.equal(await tx.product_details.findUnique({
            where: { product_id: item.product_id }
        }), null);
        console.log('PASS 5: test product deleted; details removed by cascade');
    });

    assert.equal(await prisma.products.count(), 10);
    assert.equal(await prisma.product_details.count(), 10);
    assert.equal(await prisma.products.count({ where: { sku: 'LAB6-TEST' } }), 0);
    console.log('PASS 6: original product and detail counts restored');
    console.log('All 6 Prisma Client tests passed');
}

main().catch(error => {
    console.error(error.message);
    process.exitCode = 1;
}).finally(() => prisma.$disconnect());
