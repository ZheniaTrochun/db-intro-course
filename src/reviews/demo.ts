import { sql } from '../shared/sql';
import { AppError } from '../shared/errors';
import { createReviewWithPhotos, deleteReview, editReview } from './service';
import { latestVenueReviews, userFavorites } from './repository';
import { monthlyRatingTrend } from './analytics';

const day = (d: Date) => d.toISOString().slice(0, 10);

export async function runReviewsDemo(): Promise<void> {
  const [pick] = await sql<{ venue_id: number; user_id: number }>(`
    SELECT v.venue_id, u.user_id
    FROM venue v CROSS JOIN users u
    WHERE v.status = 'approved' AND u.role = 'user'
      AND NOT EXISTS (SELECT 1 FROM user_deletion d WHERE d.user_id = u.user_id)
      AND NOT EXISTS (SELECT 1 FROM review r WHERE r.venue_id = v.venue_id AND r.user_id = u.user_id)
    ORDER BY v.venue_id, u.user_id
    LIMIT 1`);
  if (!pick) {
    console.log('[reviews] немає вільної пари заклад + користувач');
    return;
  }
  const venueId = pick.venue_id, userId = pick.user_id;

  console.log(`\n1. Створення відгуку з двома фото (заклад ${venueId}, користувач ${userId})`);
  const created = await createReviewWithPhotos({
    venueId, userId, rating: 7, text: 'Шаурма норм, але лаваш трохи сухий',
    visitedOn: day(new Date()), photoUrls: ['https://img.shawarmap.test/demo-1.jpg', 'https://img.shawarmap.test/demo-2.jpg'],
  });
  console.log({ reviewId: created.reviewId, rating: created.rating, photos: created.photos.map((p) => p.photoId), updatedAt: created.updatedAt });

  console.log('\n2. Редагування з правильною версією (updatedAt)');
  const edited = await editReview({ reviewId: created.reviewId, userId, expectedUpdatedAt: created.updatedAt, rating: 9, text: 'Другий раз було краще, ставлю 9' });
  console.log({ reviewId: edited?.reviewId, rating: edited?.rating, updatedAt: edited?.updatedAt });

  console.log('\n3. Редагування зі старою версією, як у другій вкладці');
  try {
    await editReview({ reviewId: created.reviewId, userId, expectedUpdatedAt: created.updatedAt, rating: 3 });
  } catch (e) {
    console.log(e instanceof AppError ? `${e.name}: ${e.message}` : e);
  }

  console.log(`\n4. Останні відгуки закладу ${venueId}, сторінка 1 по 3`);
  const latest = await latestVenueReviews(venueId, { limit: 3, offset: 0 });
  console.log(`усього видимих: ${latest.total}`);
  console.table(latest.items.map((r) => ({ id: r.reviewId, rating: r.rating, author: r.author, created: day(r.createdAt) })));

  const [fan] = await sql<{ user_id: number }>(`SELECT user_id FROM user_favorite GROUP BY user_id ORDER BY COUNT(*) DESC, user_id LIMIT 1`);
  if (fan) {
    console.log(`\n5. Обрані заклади користувача ${fan.user_id}`);
    console.table((await userFavorites(fan.user_id)).map((f) => ({ venue: f.venueId, name: f.name, added: day(f.addedAt) })));
  }

  console.log('\n6. Середня оцінка по місяцях і зміна відносно попереднього (DATE_TRUNC + LAG)');
  console.table(await monthlyRatingTrend());

  console.log(`\n7. Видалення відгуку ${created.reviewId} разом з фото і коментарями`);
  console.log(await deleteReview({ reviewId: created.reviewId, userId }));
}
