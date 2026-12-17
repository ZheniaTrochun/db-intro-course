import { ValidationError } from '../shared/errors';

export interface CreateReviewInput {
  venueId: number; userId: number;
  rating: number; text: string; visitedOn: string;
  photoUrls: string[];
}

export interface EditReviewInput {
  reviewId: number; userId: number; expectedUpdatedAt: Date;
  rating?: number; text?: string; visitedOn?: string;
}

export interface Page { limit?: number; offset?: number }

export const MAX_PHOTOS = 10;

const today = () => {
  const now = new Date();
  return new Date(now.getTime() - now.getTimezoneOffset() * 60_000).toISOString().slice(0, 10);
};

function checkRating(rating: number): void {
  if (!Number.isInteger(rating) || rating < 1 || rating > 10) throw new ValidationError('Rating must be an integer from 1 to 10');
}

function checkText(text: string): void {
  if (!text.trim()) throw new ValidationError('Text is required');
}

function checkVisitedOn(date: string): void {
  const d = new Date(`${date}T00:00:00Z`);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(date) || Number.isNaN(d.getTime()) || d.toISOString().slice(0, 10) !== date)
    throw new ValidationError('Visit date must be YYYY-MM-DD');
  if (date > today()) throw new ValidationError('Visit date cannot be in the future');
}

function checkPhotos(urls: string[]): void {
  if (urls.length > MAX_PHOTOS) throw new ValidationError(`At most ${MAX_PHOTOS} photos per review`);
  if (urls.some((u) => !/^https?:\/\/\S+$/i.test(u))) throw new ValidationError('Photo URL must start with http:// or https://');
  if (new Set(urls).size !== urls.length) throw new ValidationError('Duplicate photo URL');
}

export function validateCreate(i: CreateReviewInput): void {
  checkRating(i.rating);
  checkText(i.text);
  checkVisitedOn(i.visitedOn);
  checkPhotos(i.photoUrls);
}

export function validateEdit(i: EditReviewInput): void {
  if (!(i.expectedUpdatedAt instanceof Date) || Number.isNaN(i.expectedUpdatedAt.getTime()))
    throw new ValidationError('expectedUpdatedAt is required');
  if (i.rating === undefined && i.text === undefined && i.visitedOn === undefined)
    throw new ValidationError('Nothing to update');
  if (i.rating !== undefined) checkRating(i.rating);
  if (i.text !== undefined) checkText(i.text);
  if (i.visitedOn !== undefined) checkVisitedOn(i.visitedOn);
}

export function validatePage(p: Page = {}): Required<Page> {
  const limit = p.limit ?? 10, offset = p.offset ?? 0;
  if (!Number.isInteger(limit) || limit < 1 || limit > 50) throw new ValidationError('Limit must be from 1 to 50');
  if (!Number.isInteger(offset) || offset < 0) throw new ValidationError('Offset cannot be negative');
  return { limit, offset };
}
