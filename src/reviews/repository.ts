import { db } from '../prisma/db';
import { Page, validatePage } from './validators';

export async function latestVenueReviews(venueId: number, page: Page = {}) {
  const { limit, offset } = validatePage(page);
  const visible = () => db.orm.public.Review.where({ venueId, status: 'visible' });

  const { n: total } = await visible().aggregate((a) => ({ n: a.count() }));
  const rows = await visible()
    .include('user')
    .orderBy((r) => r.createdAt.desc())
    .orderBy((r) => r.reviewId.desc())
    .limit(limit).offset(offset)
    .all();

  const items = rows.map((r) => ({
    reviewId: r.reviewId, rating: r.rating, text: r.text, visitedOn: r.visitedOn,
    author: r.user?.displayName ?? null, createdAt: r.createdAt, updatedAt: r.updatedAt,
  }));
  return { total: Number(total), limit, offset, items };
}

export async function userFavorites(userId: number, page: Page = {}) {
  const { limit, offset } = validatePage(page);
  const rows = await db.orm.public.UserFavorite.where({ userId })
    .include('venue')
    .orderBy((r) => r.createdAt.desc())
    .orderBy((r) => r.venueId.asc())
    .limit(limit).offset(offset)
    .all();

  return rows.map((f) => ({
    venueId: f.venueId, name: f.venue.name, address: f.venue.address,
    status: f.venue.status, addedAt: f.createdAt,
  }));
}
