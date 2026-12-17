import { describe, it, expect } from 'vitest';
import { MAX_PHOTOS, validateCreate, validateEdit, validatePage } from '../../src/reviews/validators';
import { ValidationError } from '../../src/shared/errors';

const ok = {
  venueId: 1, userId: 1, rating: 8, text: 'Смачно', visitedOn: '2026-03-01',
  photoUrls: ['https://img.test/1.jpg', 'http://img.test/2.jpg'],
};

describe('validateCreate', () => {
  it('accepts a valid review', () => {
    expect(() => validateCreate(ok)).not.toThrow();
    expect(() => validateCreate({ ...ok, photoUrls: [] })).not.toThrow();
  });

  it.each([0, 11, 7.5, NaN])('rejects rating %s', (rating) => {
    expect(() => validateCreate({ ...ok, rating })).toThrow(ValidationError);
  });

  it('rejects empty text', () => {
    expect(() => validateCreate({ ...ok, text: '   ' })).toThrow('Text is required');
  });

  it.each(['2026-02-30', '01.03.2026', '2026-3-1', ''])('rejects bad date %s', (visitedOn) => {
    expect(() => validateCreate({ ...ok, visitedOn })).toThrow('YYYY-MM-DD');
  });

  it('rejects a visit date in the future', () => {
    const next = new Date(Date.now() + 3 * 86_400_000).toISOString().slice(0, 10);
    expect(() => validateCreate({ ...ok, visitedOn: next })).toThrow('future');
  });

  it('checks photo urls', () => {
    const many = Array.from({ length: MAX_PHOTOS + 1 }, (_, i) => `https://img.test/${i}.jpg`);
    expect(() => validateCreate({ ...ok, photoUrls: many })).toThrow(`At most ${MAX_PHOTOS}`);
    expect(() => validateCreate({ ...ok, photoUrls: ['ftp://img.test/1.jpg'] })).toThrow('http');
    expect(() => validateCreate({ ...ok, photoUrls: ['https://a.test/1.jpg', 'https://a.test/1.jpg'] })).toThrow('Duplicate');
  });
});

describe('validateEdit', () => {
  const base = { reviewId: 1, userId: 1, expectedUpdatedAt: new Date() };

  it('needs at least one field', () => {
    expect(() => validateEdit(base)).toThrow('Nothing to update');
    expect(() => validateEdit({ ...base, rating: 5 })).not.toThrow();
  });

  it('needs a valid expectedUpdatedAt', () => {
    expect(() => validateEdit({ ...base, expectedUpdatedAt: new Date('nope'), rating: 5 })).toThrow('expectedUpdatedAt');
  });

  it('checks only the fields that were passed', () => {
    expect(() => validateEdit({ ...base, rating: 12 })).toThrow(ValidationError);
    expect(() => validateEdit({ ...base, text: '' })).toThrow(ValidationError);
    expect(() => validateEdit({ ...base, visitedOn: '2026-13-01' })).toThrow(ValidationError);
  });
});

describe('validatePage', () => {
  it('uses defaults', () => {
    expect(validatePage()).toEqual({ limit: 10, offset: 0 });
  });

  it.each([{ limit: 0 }, { limit: 51 }, { offset: -1 }, { limit: 2.5 }])('rejects %o', (p) => {
    expect(() => validatePage(p)).toThrow(ValidationError);
  });
});
