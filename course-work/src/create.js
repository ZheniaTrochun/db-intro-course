const { prisma, check, int, text, money } = require('./db');

function normalizeItems(items) {
  check(Array.isArray(items) && items.length, 'Замовлення без товарів');
  const list = items.map((i) => ({ product_id: int(i.product_id, 'product_id'), quantity: int(i.quantity, 'quantity') }));
  check(new Set(list.map((i) => i.product_id)).size === list.length, 'Товари повторюються');
  return list.sort((a, b) => a.product_id - b.product_id); // однаковий порядок блокувань
}

async function createOrder({ address_id, items }) {
  const id = int(address_id, 'address_id');
  const list = normalizeItems(items);
  return prisma.$transaction(async (tx) => {
    check(await tx.address.findUnique({ where: { address_id: id } }), 'Адресу не знайдено', 404);
    const rows = [];
    for (const item of list) {
      // умовний UPDATE не дає продати більше, ніж є на складі
      const { count } = await tx.product.updateMany({
        where: { product_id: item.product_id, is_active: true, stock_qty: { gte: item.quantity } },
        data: { stock_qty: { decrement: item.quantity }, version: { increment: 1 } },
      });
      check(count === 1, `Товар ${item.product_id} недоступний або його замало`, 409);
      const p = await tx.product.findUnique({ where: { product_id: item.product_id } });
      rows.push({ ...item, unit_price: p.price });
    }
    return tx.orders.create({ data: { address_id: id, order_item: { create: rows } }, include: { order_item: true } });
  });
}

async function registerCustomer({ first_name, last_name, email, phone, address = {} }) {
  const mail = text(email, 'email').toLowerCase();
  check(/^\S+@\S+\.\S+$/.test(mail), 'Некоректний email');
  const a = Object.fromEntries(['city', 'street', 'building', 'postal_code'].map((k) => [k, text(address[k], k)]));
  return prisma.customer.create({
    data: { first_name: text(first_name, 'first_name'), last_name: text(last_name, 'last_name'), email: mail, phone, address: { create: a } },
    include: { address: true },
  });
}

async function createCategory({ name, description, products }) {
  check(Array.isArray(products) && products.length, 'Додайте хоча б один товар');
  const create = products.map((p) => {
    const stock_qty = Number(p.stock_qty ?? 0);
    check(Number.isInteger(stock_qty) && stock_qty >= 0, 'Некоректний залишок');
    return { name: text(p.name, 'name'), price: money(p.price), stock_qty };
  });
  return prisma.category.create({
    data: { name: text(name, 'name'), details: description ? { create: { description } } : undefined, product: { create } },
    include: { details: true, product: true },
  });
}
module.exports = { normalizeItems, createOrder, registerCustomer, createCategory };
