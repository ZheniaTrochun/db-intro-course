const { prisma, int } = require('./db');
const page = (q) => ({ take: Math.min(int(q.limit ?? 20, 'limit'), 100), skip: (int(q.page ?? 1, 'page') - 1) * Math.min(int(q.limit ?? 20, 'limit'), 100) });

module.exports = {
  products: (q) => prisma.product.findMany({
    where: { is_active: true, ...(q.category_id && { category_id: int(q.category_id, 'category_id') }) },
    orderBy: [{ price: 'desc' }, { product_id: 'asc' }], ...page(q) }),
  search: (q) => prisma.product.findMany({
    where: { is_active: true, name: { contains: String(q.text ?? ''), mode: 'insensitive' } }, orderBy: { name: 'asc' }, ...page(q) }),
  orders: (q) => prisma.orders.findMany({
    where: { status: q.status ?? 'new' }, include: { address: { include: { customer: true } } }, orderBy: { order_date: 'desc' }, ...page(q) }),
  customerOrders: (q) => prisma.orders.findMany({
    where: { address: { customer_id: int(q.customer_id, 'customer_id') } }, include: { order_item: true }, orderBy: { order_date: 'desc' }, ...page(q) }),
  reviews: (q) => prisma.review.findMany({
    where: { product_id: int(q.product_id, 'product_id') }, include: { customer: { select: { first_name: true } } }, orderBy: { created_at: 'desc' }, ...page(q) }),
  categories: (q) => prisma.category.findMany({ include: { details: true }, orderBy: { name: 'asc' }, ...page(q) }),
};
