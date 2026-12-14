import { sql } from "../shared/sql";
import { AppError } from "../shared/errors";
import { moderateVenue, deleteRejectedVenue } from "./service";
import { venuesByCity, venueDetails } from "./repository";
import { venueRatingByCity } from "./analytics";

export async function runVenuesDemo(): Promise<void> {
  const [pending] = await sql<{ venue_id: number }>(`
    SELECT venue_id FROM venue WHERE status = 'pending' ORDER BY venue_id LIMIT 1`);
  const [moderator] = await sql<{ user_id: number }>(`
    SELECT user_id FROM users
    WHERE role IN ('moderator', 'admin')
      AND NOT EXISTS (SELECT 1 FROM user_deletion d WHERE d.user_id = users.user_id)
    ORDER BY user_id LIMIT 1`);

  if (pending && moderator) {
    console.log(`\n1. Модерація закладу ${pending.venue_id}`);
    const moderated = await moderateVenue({
      venueId: pending.venue_id,
      moderatorId: moderator.user_id,
      action: "approve",
      note: "Демо-схвалення",
    });
    console.log({ venueId: moderated?.venueId, status: moderated?.status });

    console.log("\n2. Повторна модерація має бути конфліктом");
    try {
      await moderateVenue({
        venueId: pending.venue_id,
        moderatorId: moderator.user_id,
        action: "reject",
      });
    } catch (e) {
      console.log(e instanceof AppError ? `${e.name}: ${e.message}` : e);
    }
  } else {
    console.log("[venues] немає pending-закладу або модератора");
  }

  const [rejected] = await sql<{ venue_id: number }>(`
    SELECT venue_id FROM venue WHERE status = 'rejected' ORDER BY venue_id LIMIT 1`);
  if (rejected && moderator) {
    console.log(`\n3. Видалення відхиленого закладу ${rejected.venue_id}`);
    console.log(
      await deleteRejectedVenue({
        venueId: rejected.venue_id,
        moderatorId: moderator.user_id,
      }),
    );
  }

  const [city] = await sql<{ city_id: number }>(
    `SELECT city_id FROM city ORDER BY city_id LIMIT 1`,
  );
  if (city) {
    console.log(`\n4. Заклади міста ${city.city_id}`);
    const page = await venuesByCity(city.city_id, {
      limit: 10,
      offset: 0,
      sort: "name",
      order: "asc",
    });
    console.log(`усього: ${page.total}`);
    console.table(
      page.items.map((v) => ({
        id: v.venue_id,
        name: v.name,
        status: v.status,
      })),
    );
  }

  const [approved] = await sql<{ venue_id: number }>(`
    SELECT venue_id FROM venue WHERE status = 'approved' ORDER BY venue_id LIMIT 1`);
  if (approved) {
    console.log(`\n5. Сторінка закладу ${approved.venue_id}`);
    const venue = await venueDetails(approved.venue_id);
    console.table(
      venue.menuItems.map((m) => ({
        name: m.name,
        price: m.price,
        available: m.is_available,
      })),
    );
  }

  console.log("\n6. Рейтинг закладів у містах");
  console.table(await venueRatingByCity());
}
