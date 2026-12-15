const express = require('express');
const { PrismaClient } = require('@prisma/client');

const app = express();
const prisma = new PrismaClient();
const PORT = process.env.PORT || 3000;

app.use(express.json());

// Перевірка стану сервера та з'єднання з БД
app.get('/health', async (req, res) => {
    try {
        await prisma.$queryRaw`SELECT 1`;
        res.json({ status: 'ok', db: 'connected' });
    } catch (err) {
        res.status(500).json({ status: 'error', error: err.message });
    }
});

// Отримати всі доступні товари (або всі, якщо передати ?all=true)
app.get('/products', async (req, res) => {
    try {
        const where = req.query.all === 'true' ? {} : { is_available: true };
        const products = await prisma.products.findMany({
            where,
            include: {
                brands: true,
                categories: true,
                reviews: true,
            },
            orderBy: { product_id: 'asc' },
        });
        res.json(products);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// Отримати товар за ID
app.get('/products/:id', async (req, res) => {
    const id = Number(req.params.id);
    if (Number.isNaN(id)) {
        return res.status(400).json({ error: 'Некоректний ID товару' });
    }

    try {
        const product = await prisma.products.findUnique({
            where: { product_id: id },
            include: {
                brands: true,
                categories: true,
                reviews: true,
            },
        });

        if (!product) {
            return res.status(404).json({ error: 'Товар не знайдено' });
        }

        res.json(product);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// Створити новий товар
app.post('/products', async (req, res) => {
    const { name, price, stock_quantity, category_id, brand_id, is_available } = req.body;

    try {
        const created = await prisma.products.create({
            data: {
                name,
                price,
                stock_quantity: stock_quantity !== undefined ? Number(stock_quantity) : 0,
                                                     category_id: Number(category_id),
                                                     brand_id: Number(brand_id),
                                                     is_available: is_available !== undefined ? Boolean(is_available) : true,
            },
        });
        res.status(201).json(created);
    } catch (err) {
        res.status(400).json({ error: err.message });
    }
});

// Оновити товар (наприклад, ціну, залишок або is_available)
app.patch('/products/:id', async (req, res) => {
    const id = Number(req.params.id);
    if (Number.isNaN(id)) {
        return res.status(400).json({ error: 'Некоректний ID товару' });
    }

    const data = {};
    if (req.body.name !== undefined) data.name = req.body.name;
    if (req.body.price !== undefined) data.price = req.body.price;
    if (req.body.stock_quantity !== undefined) data.stock_quantity = Number(req.body.stock_quantity);
    if (req.body.is_available !== undefined) data.is_available = Boolean(req.body.is_available);

    try {
        const updated = await prisma.products.update({
            where: { product_id: id },
            data,
        });
        res.json(updated);
    } catch (err) {
        res.status(400).json({ error: err.message });
    }
});

// Видалити товар за ID
app.delete('/products/:id', async (req, res) => {
    const id = Number(req.params.id);
    if (Number.isNaN(id)) {
        return res.status(400).json({ error: 'Некоректний ID товару' });
    }

    try {
        await prisma.products.delete({
            where: { product_id: id },
        });
        res.status(204).send();
    } catch (err) {
        res.status(400).json({ error: err.message });
    }
});

// Отримати всі відгуки
app.get('/reviews', async (req, res) => {
    try {
        const reviews = await prisma.reviews.findMany({
            include: {
                products: true,
                customers: true,
            },
            orderBy: { review_id: 'desc' },
        });
        res.json(reviews);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// Додати відгук
app.post('/reviews', async (req, res) => {
    const { rating, comment, product_id, customer_id } = req.body;

    try {
        const createdReview = await prisma.reviews.create({
            data: {
                rating: Number(rating),
                                                          comment: comment || null,
                                                          product_id: Number(product_id),
                                                          customer_id: Number(customer_id),
            },
        });
        res.status(201).json(createdReview);
    } catch (err) {
        res.status(400).json({ error: err.message });
    }
});

// Отримати категорії та бренди
app.get('/categories', async (req, res) => {
    try {
        const categories = await prisma.categories.findMany({ orderBy: { category_id: 'asc' } });
        res.json(categories);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

app.get('/brands', async (req, res) => {
    try {
        const brands = await prisma.brands.findMany({ orderBy: { brand_id: 'asc' } });
        res.json(brands);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

process.on('SIGINT', async () => {
    await prisma.$disconnect();
    process.exit(0);
});

app.listen(PORT, () => {
    console.log(`Server running on http://localhost:${PORT}`);
});
