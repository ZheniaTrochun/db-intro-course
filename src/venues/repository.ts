import { sql } from "../shared/sql";
import { NotFoundError } from "../shared/errors";
import { VenuePage, validateVenueId, validateVenuePage } from "./validators";

export interface VenueListItem {
  venue_id: number;
  city_id: number;
  name: string;
  description: string;
  address: string;
  status: "pending" | "approved" | "rejected";
  latitude: number;
  longitude: number;
  phone_number: string;
  website: string;
  created_at: Date;
}

export async function venuesByCity(
  cityId: number,
  page: VenuePage | "pending" | "approved" | "rejected" = {},
) {
  validateVenueId(cityId);
  const normalizedPage = typeof page === "string" ? { status: page } : page;
  const { status, limit, offset, sort, order } =
    validateVenuePage(normalizedPage);

  const conditions = ["v.city_id = $1"];
  const params: unknown[] = [cityId];
  if (status) {
    conditions.push(`v.status = $${params.length + 1}`);
    params.push(status);
  }

  const limitParam = `$${params.length + 1}`;
  params.push(limit);
  const offsetParam = `$${params.length + 1}`;
  params.push(offset);
  const orderBy =
    sort === "name"
      ? `v.name ${order.toUpperCase()}, v.venue_id ${order.toUpperCase()}`
      : `v.created_at ${order.toUpperCase()}, v.venue_id ${order.toUpperCase()}`;

  const rows = await sql<VenueListItem & { total: number }>(
    `SELECT v.venue_id, v.city_id, v.name, v.description, v.address, v.status,
            v.latitude, v.longitude, v.phone_number, v.website, v.created_at,
            COUNT(*) OVER()::int AS total
     FROM venue v
     WHERE ${conditions.join(" AND ")}
     ORDER BY ${orderBy}
     LIMIT ${limitParam} OFFSET ${offsetParam}`,
    params,
  );

  let total = rows[0]?.total;
  if (total === undefined) {
    const [{ count }] = await sql<{ count: number }>(
      `SELECT COUNT(*)::int AS count FROM venue v WHERE ${conditions.join(" AND ")}`,
      params.slice(0, status ? 2 : 1),
    );
    total = count;
  }

  return {
    total,
    limit,
    offset,
    items: rows.map(({ total: _total, ...item }) => item),
  };
}

export async function venueDetails(venueId: number) {
  validateVenueId(venueId);
  const [venue] = await sql<VenueListItem>(
    `SELECT venue_id, city_id, name, description, address, status,
            latitude, longitude, phone_number, website, created_at
     FROM venue WHERE venue_id = $1`,
    [venueId],
  );
  if (!venue) throw new NotFoundError(`Заклад ${venueId} не знайдено`);

  const menu = await sql<{
    menu_item_id: number;
    name: string;
    description: string;
    price: string;
    is_available: boolean;
  }>(
    `SELECT menu_item_id, name, description, price::text AS price, is_available
     FROM menu_item WHERE venue_id = $1
     ORDER BY menu_item_id`,
    [venueId],
  );
  return { ...venue, menu, menuItems: menu };
}

export const getVenueDetails = venueDetails;
export const venuePage = venuesByCity;
export const venuesByCityWithPagination = venuesByCity;
export const venuesInCity = venuesByCity;
export const venueWithMenu = venueDetails;
