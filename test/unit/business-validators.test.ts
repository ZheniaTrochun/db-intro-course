import { describe, expect, it } from 'vitest';
import { ValidationError } from '../../src/shared/errors';
import {
  validateApproveClaim,
  validatePromotionInput,
  validateUserId,
  type CreatePromotionInput,
} from '../../src/business/validators';

const valid = (): CreatePromotionInput => ({
  venueId: 1,
  userId: 1,
  type: 'offer',
  title: 'Shawarma day',
  description: 'Two for one',
  imageUrl: 'https://example.com/a.png',
  startsAt: new Date('2026-01-01T00:00:00Z'),
  endsAt: new Date('2026-01-31T00:00:00Z'),
});

describe('validatePromotionInput', () => {
  it('accepts valid input', () => {
    expect(() => validatePromotionInput(valid())).not.toThrow();
  });

  it('accepts a single-instant promotion (endsAt = startsAt) and no type', () => {
    const i = valid();
    delete i.type;
    i.endsAt = i.startsAt;
    expect(() => validatePromotionInput(i)).not.toThrow();
  });

  it.each([
    ['empty title', { title: '   ' }],
    ['empty description', { description: '' }],
    ['bad image url', { imageUrl: 'ftp://x/y.png' }],
    ['unknown type', { type: 'banner' as never }],
    ['invalid startsAt', { startsAt: new Date('nope') }],
    ['invalid endsAt', { endsAt: new Date('nope') }],
    ['endsAt before startsAt', { endsAt: new Date('2025-12-31T00:00:00Z') }],
    ['non-integer venueId', { venueId: 1.5 }],
    ['zero userId', { userId: 0 }],
  ])('rejects: %s', (_name, patch) => {
    expect(() => validatePromotionInput({ ...valid(), ...patch })).toThrow(ValidationError);
  });
});

describe('validateApproveClaim', () => {
  it('accepts valid input with and without note', () => {
    expect(() => validateApproveClaim({ claimId: 1, reviewerId: 2 })).not.toThrow();
    expect(() => validateApproveClaim({ claimId: 1, reviewerId: 2, note: 'ok' })).not.toThrow();
  });

  it('rejects bad ids', () => {
    expect(() => validateApproveClaim({ claimId: 0, reviewerId: 2 })).toThrow(ValidationError);
    expect(() => validateApproveClaim({ claimId: 1, reviewerId: -1 })).toThrow(ValidationError);
  });

  it('rejects a non-string note', () => {
    expect(() => validateApproveClaim({ claimId: 1, reviewerId: 2, note: 5 as never })).toThrow(ValidationError);
  });
});

describe('validateUserId', () => {
  it('rejects non-positive ids', () => {
    expect(() => validateUserId(0)).toThrow(ValidationError);
    expect(() => validateUserId(3)).not.toThrow();
  });
});