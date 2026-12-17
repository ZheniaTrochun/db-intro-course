import { ValidationError } from "../shared/errors";

export interface ProposeVenueInput {
  cityId: number;
  createdBy: number;
  name: string;
  description: string;
  address: string;
  latitude: number;
  longitude: number;
  phone: string;
  website: string;
  typeIds: number[];
  featureIds: number[];
  hours: { weekday: number; opensAt: string; closesAt: string }[];
  menu: { name: string; description: string; price: string }[];
}

export type VenueModerationAction = "approve" | "reject" | "request_changes";

export interface ModerateVenueInput {
  venueId: number;
  moderatorId: number;
  action: VenueModerationAction;
  note?: string;
}

export interface DeleteRejectedVenueInput {
  venueId: number;
  moderatorId?: number;
}

export interface VenuePage {
  status?: "pending" | "approved" | "rejected";
  limit?: number;
  offset?: number;
  sort?: "name" | "createdAt";
  order?: "asc" | "desc";
}

export function validateProposal(i: ProposeVenueInput): void {
  if (!i.name.trim()) throw new ValidationError("Name is required");
  if (i.latitude < -90 || i.latitude > 90)
    throw new ValidationError("Latitude is out of range");
  if (i.longitude < -180 || i.longitude > 180)
    throw new ValidationError("Longitude is out of range");
  const days = i.hours.map((h) => h.weekday);
  if (days.some((d) => d < 1 || d > 7))
    throw new ValidationError("Weekday must be between 1 and 7");
  if (new Set(days).size !== days.length)
    throw new ValidationError("Duplicate weekday");
  if (i.menu.some((m) => Number(m.price) < 0))
    throw new ValidationError("Price cannot be negative");
}

export function validateVenueId(venueId: number): void {
  if (!Number.isInteger(venueId) || venueId < 1)
    throw new ValidationError("venueId must be a positive integer");
}

export function validateUserId(userId: number): void {
  if (!Number.isInteger(userId) || userId < 1)
    throw new ValidationError("userId must be a positive integer");
}

export function validateModeration(input: ModerateVenueInput): void {
  validateVenueId(input.venueId);
  validateUserId(input.moderatorId);
  if (!["approve", "reject", "request_changes"].includes(input.action))
    throw new ValidationError(
      "Action must be approve, reject, or request_changes",
    );
}

export function validateDeleteRejectedVenue(
  input: DeleteRejectedVenueInput,
): void {
  validateVenueId(input.venueId);
  if (input.moderatorId !== undefined) validateUserId(input.moderatorId);
}

export function validateVenuePage(
  page: VenuePage = {},
): Required<Omit<VenuePage, "status">> & { status?: VenuePage["status"] } {
  const limit = page.limit ?? 10;
  const offset = page.offset ?? 0;
  const sort = page.sort ?? "createdAt";
  const order = page.order ?? "desc";
  if (!Number.isInteger(limit) || limit < 1 || limit > 50)
    throw new ValidationError("Limit must be from 1 to 50");
  if (!Number.isInteger(offset) || offset < 0)
    throw new ValidationError("Offset cannot be negative");
  if (
    page.status !== undefined &&
    !["pending", "approved", "rejected"].includes(page.status)
  )
    throw new ValidationError("Invalid venue status");
  if (!["name", "createdAt"].includes(sort))
    throw new ValidationError("Invalid venue sort");
  if (!["asc", "desc"].includes(order))
    throw new ValidationError("Invalid venue order");
  return { status: page.status, limit, offset, sort, order };
}
