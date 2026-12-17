// Демо-дані. Якщо в базі вже щось є, нічого не робимо: контейнер можна перезапускати.
exports.seed = async (knex) => {
  if (await knex('accounts').first()) return;

  await knex.transaction(async (trx) => {
    await trx('accounts').insert([
      { full_name: 'Олена Савчук', email: 'olena.savchuk@example.com' },
      { full_name: 'Максим Коваль', email: 'maksym.koval@example.com' },
      { full_name: 'Ірина Мельник', email: 'iryna.melnyk@example.com' },
      { full_name: 'Андрій Бондар', email: 'andrii.bondar@example.com' },
      { full_name: 'Працівник магазину', email: 'staff@example.com', role: 'staff' },
    ]);
    await trx('categories').insert([{ name: 'Смартфони' }, { name: 'Ноутбуки' }, { name: 'Планшети' }]);
    await trx('brands').insert([{ name: 'Apple' }, { name: 'Google' }, { name: 'Lenovo' }, { name: 'Samsung' }]);

    const product = (category_id, brand_id, model, price, stock_quantity) =>
      ({ category_id, brand_id, model, price, stock_quantity });
    await trx('products').insert([
      product(1, 4, 'Galaxy S25', 34999, 8),
      product(1, 1, 'iPhone 16', 41999, 5),
      product(1, 2, 'Pixel 9', 32999, 4),
      product(1, 4, 'Galaxy A56', 18999, 12),
      product(2, 3, 'ThinkPad E16', 52999, 3),
      product(2, 1, 'MacBook Air 13', 54999, 4),
      product(3, 1, 'iPad Air', 29999, 6),
      product(3, 4, 'Galaxy Tab S10', 36999, 2),
    ]);

    // [покупець, дата, статус, оплата, [[товар, кількість, ціна], ...]]
    const orders = [
      [1, '2026-10-05', 'delivered', 'card_online', [[1, 1, 35999], [7, 1, 29999]]],
      [2, '2026-10-12', 'delivered', 'cash_on_delivery', [[5, 1, 52999]]],
      [3, '2026-10-20', 'delivered', 'card_online', [[4, 2, 18999]]],
      [4, '2026-10-27', 'cancelled', 'card_online', [[6, 1, 54999]]],
      [1, '2026-11-03', 'delivered', 'card_online', [[6, 1, 54999]]],
      [4, '2026-11-11', 'delivered', 'card_online', [[2, 2, 41999], [3, 1, 32999]]],
      [2, '2026-11-18', 'delivered', 'cash_on_delivery', [[4, 1, 18999], [8, 1, 36999]]],
      [3, '2026-11-27', 'delivered', 'card_online', [[1, 1, 32999], [5, 1, 49999]]],
      [1, '2026-12-02', 'shipped', 'card_online', [[2, 1, 41999]]],
      [2, '2026-12-07', 'paid', 'card_online', [[6, 1, 54999], [7, 2, 29999]]],
      [4, '2026-12-14', 'new', 'cash_on_delivery', [[3, 1, 32999]]],
    ];
    const addresses = ['м. Київ, вул. Хрещатик, 10', 'м. Львів, вул. Городоцька, 20',
      'м. Дніпро, просп. Поля, 30', 'м. Одеса, вул. Дерибасівська, 5'];
    for (const [account_id, date, status, payment_method, items] of orders) {
      const [{ order_id }] = await trx('customer_orders').insert({
        account_id, status, payment_method,
        created_at: `${date}T12:00:00+02:00`,
        delivery_address: addresses[account_id - 1],
      }).returning('order_id');
      await trx('order_items').insert(items.map(([product_id, quantity, unit_price]) =>
        ({ order_id, product_id, quantity, unit_price })));
    }

    await trx('reviews').insert([
      { product_id: 1, account_id: 1, rating: 5, comment: 'Швидкий, камера супер' },
      { product_id: 1, account_id: 3, rating: 4, comment: 'Гарний, але гріється' },
      { product_id: 5, account_id: 2, rating: 5, comment: 'Зручна клавіатура' },
      { product_id: 4, account_id: 3, rating: 3, comment: null },
    ]);
  });
};
