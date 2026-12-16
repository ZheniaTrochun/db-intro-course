import { ValidationError } from '../shared/errors';

export type PromotionType = 'featured' | 'offer';

export interface CreatePromotionInput {
  venueId: number;
  userId: number;
  type?: PromotionType;
  title: string;
  description: string;
  imageUrl: string;
  startsAt: Date;
  endsAt: Date;
}

export interface ApproveClaimInput {
  claimId: number;
  reviewerId: number;
  note?: string;
}

export interface RecommendInput {
  cityId: number;
  latitude: number;
  longitude: number;
  userId?: number;
  maxDistanceKm?: number;
  maxAvgPrice?: number;
  typeIds?: number[];
  featureIds?: number[];
  openOnly?: boolean;
  limit?: number;
  now?: Date;
}

const PROMOTION_TYPES: readonly string[] = ['featured', 'offer'];

function checkId(value: number, name: string): void {
  if (!Number.isInteger(value) || value < 1) throw new ValidationError(`${name} must be a positive integer`);
}

function checkDate(value: Date, name: string): void {
  if (!(value instanceof Date) || Number.isNaN(value.getTime())) throw new ValidationError(`${name} must be a valid date`);
}

export function validatePromotionInput(i: CreatePromotionInput): void {
  checkId(i.venueId, 'venueId');
  checkId(i.userId, 'userId');
  if (typeof i.title !== 'string' || !i.title.trim()) throw new ValidationError('Title is required');
  if (typeof i.description !== 'string' || !i.description.trim()) throw new ValidationError('Description is required');
  if (typeof i.imageUrl !== 'string' || !/^https?:\/\/\S+$/i.test(i.imageUrl))
    throw new ValidationError('Image URL must start with http:// or https://');
  if (i.type !== undefined && !PROMOTION_TYPES.includes(i.type)) throw new ValidationError('Type must be featured or offer');
  checkDate(i.startsAt, 'startsAt');
  checkDate(i.endsAt, 'endsAt');
  if (i.endsAt < i.startsAt) throw new ValidationError('endsAt must not be earlier than startsAt');
}

export function validateApproveClaim(i: ApproveClaimInput): void {
  checkId(i.claimId, 'claimId');
  checkId(i.reviewerId, 'reviewerId');
  if (i.note !== undefined && typeof i.note !== 'string') throw new ValidationError('Note must be a string');
}

export function validateUserId(userId: number): void {
  checkId(userId, 'userId');
}

export function validateVenueId(venueId: number): void {
  checkId(venueId, 'venueId');
}

export function validateRecommendInput(i: RecommendInput): void {
  checkId(i.cityId, 'cityId');
  if (i.userId !== undefined) checkId(i.userId, 'userId');
  if (!Number.isFinite(i.latitude) || Math.abs(i.latitude) > 90) throw new ValidationError('Latitude is out of range');
  if (!Number.isFinite(i.longitude) || Math.abs(i.longitude) > 180) throw new ValidationError('Longitude is out of range');
  if (i.maxDistanceKm !== undefined && !(Number.isFinite(i.maxDistanceKm) && i.maxDistanceKm > 0))
    throw new ValidationError('maxDistanceKm must be positive');
  if (i.maxAvgPrice !== undefined && !(Number.isFinite(i.maxAvgPrice) && i.maxAvgPrice >= 0))
    throw new ValidationError('maxAvgPrice must be non-negative');
  i.typeIds?.forEach((id) => checkId(id, 'typeId'));
  i.featureIds?.forEach((id) => checkId(id, 'featureId'));
  if (i.limit !== undefined && !(Number.isInteger(i.limit) && i.limit >= 1 && i.limit <= 50))
    throw new ValidationError('Limit must be from 1 to 50');
  if (i.now !== undefined) checkDate(i.now, 'now');
}