import { sql } from '../shared/sql';
import { AppError } from '../shared/errors';
import { approveVenueClaim, createPromotion, softDeleteUser } from './service';
import { activePromotionsByCity, venueStaff } from './repository';
import { promotionCtrByVenue } from './analytics';

const show = (e: unknown) => console.log(e instanceof AppError ? `${e.name}: ${e.message}` : e);

export async function runBusinessDemo(): Promise<void> {
  const [staff] = await sql<{ venue_id: number; user_id: number }>(`
    SELECT s.venue_id, s.user_id
    FROM venue_staff s
    JOIN venue v ON v.venue_id = s.venue_id AND v.status = 'approved'
    WHERE NOT EXISTS (SELECT 1 FROM user_deletion d WHERE d.user_id = s.user_id)
    ORDER BY s.venue_id, s.user_id
    LIMIT 1`);
  if (!staff) {
    console.log('[business] немає персоналу схваленого закладу');
    return;
  }

  console.log(`\n1. Створення кампанії власником (заклад ${staff.venue_id}, користувач ${staff.user_id})`);
  const day = 86_400_000;
  const promo = await createPromotion({
    venueId: staff.venue_id, userId: staff.user_id, type: 'offer',
    title: 'Шаурма дня', description: 'Друга порція за пів ціни',
    imageUrl: 'https://img.shawarmap.test/demo-promo.jpg',
    startsAt: new Date(), endsAt: new Date(Date.now() + 7 * day),
  });
  console.log({ promotionId: promo.promotionId, type: promo._type, status: promo.status, stats: promo.stats.length });

  console.log('\n2. Кампанія від користувача, який не є персоналом закладу');
  const [stranger] = await sql<{ user_id: number }>(`
    SELECT u.user_id FROM users u
    WHERE u.role = 'user'
      AND NOT EXISTS (SELECT 1 FROM user_deletion d WHERE d.user_id = u.user_id)
      AND NOT EXISTS (SELECT 1 FROM venue_staff s WHERE s.user_id = u.user_id AND s.venue_id = $1)
    ORDER BY u.user_id LIMIT 1`, [staff.venue_id]);
  if (stranger) {
    try {
      await createPromotion({
        venueId: staff.venue_id, userId: stranger.user_id, title: 'Чужа акція', description: 'x',
        imageUrl: 'https://img.shawarmap.test/x.jpg', startsAt: new Date(), endsAt: new Date(),
      });
    } catch (e) { show(e); }
  }

  const [moderator] = await sql<{ user_id: number }>(`
    SELECT user_id FROM users WHERE role IN ('moderator', 'admin') ORDER BY user_id LIMIT 1`);
  const [claimant] = await sql<{ user_id: number }>(`
    SELECT u.user_id FROM users u
    WHERE u.role = 'user'
      AND NOT EXISTS (SELECT 1 FROM user_deletion d WHERE d.user_id = u.user_id)
      AND NOT EXISTS (SELECT 1 FROM venue_staff s WHERE s.user_id = u.user_id AND s.venue_id = $1)
    ORDER BY u.user_id LIMIT 1`, [staff.venue_id]);

  if (moderator && claimant) {
    const [c1] = await sql<{ venue_claim_id: number }>(`
      INSERT INTO venue_claim(venue_id, claimant_id, contact_info, evidence)
      VALUES ($1, $2, 'demo@shawarmap.test', 'Демо: документи власника') RETURNING venue_claim_id`,
      [staff.venue_id, claimant.user_id]);
    const [c2] = await sql<{ venue_claim_id: number }>(`
      INSERT INTO venue_claim(venue_id, claimant_id, contact_info, evidence)
      VALUES ($1, $2, 'demo2@shawarmap.test', 'Демо: друга заявка') RETURNING venue_claim_id`,
      [staff.venue_id, staff.user_id]);

    console.log(`\n3. Схвалення заявки ${c1.venue_claim_id} (інша pending-заявка ${c2.venue_claim_id} має бути відхилена)`);
    const res = await approveVenueClaim({ claimId: c1.venue_claim_id, reviewerId: moderator.user_id, note: 'Документи перевірено' });
    console.log({ claim: res.claim?.status, ownerId: res.ownerId, rejectedClaims: res.rejectedClaims });

    console.log('\n4. Повторна обробка тієї самої заявки');
    try {
      await approveVenueClaim({ claimId: c1.venue_claim_id, reviewerId: moderator.user_id });
    } catch (e) { show(e); }

    console.log(`\n5. Персонал закладу ${staff.venue_id}`);
    console.table(await venueStaff(staff.venue_id));

    await sql('DELETE FROM venue_staff WHERE venue_id = $1 AND user_id = $2 AND added_by = $3',
      [staff.venue_id, claimant.user_id, moderator.user_id]);
    await sql('DELETE FROM venue_claim WHERE venue_claim_id = ANY($1::int[])', [[c1.venue_claim_id, c2.venue_claim_id]]);
  }

  console.log('\n6. Активні акції у місті');
  const [city] = await sql<{ city_id: number }>(`
    SELECT v.city_id FROM promotion p JOIN venue v ON v.venue_id = p.venue_id
    WHERE p.status = 'active' AND p.starts_at <= NOW() AND p.ends_at >= NOW()
    GROUP BY v.city_id ORDER BY COUNT(*) DESC, v.city_id LIMIT 1`);
  if (city) {
    const page = await activePromotionsByCity(city.city_id, { limit: 5 });
    console.log(`усього активних: ${page.total}`);
    console.table(page.items.map((p) => ({ id: p.promotion_id, venue: p.venue, title: p.title, type: p.type })));
  } else {
    console.log('активних акцій у сіді немає');
  }

  console.log('\n7. CTR акцій по закладах (SUM, GROUP BY, HAVING, RANK)');
  console.table(await promotionCtrByVenue(100));

  console.log('\n8. М\'яке видалення акаунта');
  const [victim] = await sql<{ user_id: number }>(`
    INSERT INTO users(email, pass_hash, display_name, role)
    VALUES ('demo-delete@shawarmap.test', 'hash', 'Demo Delete', 'user')
    ON CONFLICT (email) DO UPDATE SET display_name = EXCLUDED.display_name
    RETURNING user_id`);
  await sql('DELETE FROM user_deletion WHERE user_id = $1', [victim.user_id]);
  console.log(await softDeleteUser(victim.user_id));
  try {
    await softDeleteUser(victim.user_id);
  } catch (e) { show(e); }
  await sql('DELETE FROM user_deletion WHERE user_id = $1', [victim.user_id]);
  await sql('DELETE FROM users WHERE user_id = $1', [victim.user_id]);
  await sql('DELETE FROM promotion WHERE promotion_id = $1', [promo.promotionId]);
}