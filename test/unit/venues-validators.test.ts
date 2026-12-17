import { describe, it, expect } from 'vitest';
import {
  ProposeVenueInput, validateDeleteRejectedVenue, validateModeration, validateProposal,
  validateUserId, validateVenueId, validateVenuePage,
} from '../../src/venues/validators';
import { ValidationError } from '../../src/shared/errors';

const hour = (weekday: number) => ({ weekday, opensAt: '09:00:00', closesAt: '21:00:00' });
const ok: ProposeVenueInput = {
  cityId: 1, createdBy: 1, name: 'Шаурма', description: 'd', address: 'a',
  latitude: 50.45, longitude: 30.52, phone: '+380000000000', website: 'https://x.test',
  typeIds: [], featureIds: [], hours: [hour(1)],
  menu: [{ name: 'Шаурма', description: 'класична', price: '120.00' }],
};

describe('validateProposal', () => {
  it('accepts a valid venue', () => expect(() => validateProposal(ok)).not.toThrow());

  const bad: [Partial<ProposeVenueInput>, string][] = [
    [{ name: '   ' }, 'Name is required'],
    [{ latitude: -91 }, 'Latitude'],
    [{ longitude: 181 }, 'Longitude'],
    [{ hours: [hour(8)] }, 'Weekday'],
    [{ hours: [hour(2), hour(2)] }, 'Duplicate weekday'],
    [{ menu: [{ name: 'x', description: 'y', price: '-1' }] }, 'negative'],
  ];
  it.each(bad)('rejects %o', (patch, message) =>
    expect(() => validateProposal({ ...ok, ...patch })).toThrow(message));
});

describe('id validators', () => {
  it.each([0, -1, 1.5])('rejects %s', (id) => {
    expect(() => validateVenueId(id)).toThrow(ValidationError);
    expect(() => validateUserId(id)).toThrow(ValidationError);
  });
});

describe('validateModeration and validateDeleteRejectedVenue', () => {
  it('knows only three actions', () => {
    expect(() => validateModeration({ venueId: 1, moderatorId: 1, action: 'request_changes' })).not.toThrow();
    expect(() => validateModeration({ venueId: 1, moderatorId: 1, action: 'delete' as never })).toThrow('Action');
  });

  it('moderator is optional, but must be valid when passed', () => {
    expect(() => validateDeleteRejectedVenue({ venueId: 1 })).not.toThrow();
    expect(() => validateDeleteRejectedVenue({ venueId: 1, moderatorId: 0 })).toThrow(ValidationError);
  });
});

describe('validateVenuePage', () => {
  it('uses defaults', () =>
    expect(validateVenuePage()).toEqual({ status: undefined, limit: 10, offset: 0, sort: 'createdAt', order: 'desc' }));

  it.each([
    [{ limit: 0 }, 'Limit'],
    [{ limit: 51 }, 'Limit'],
    [{ offset: -1 }, 'Offset'],
    [{ status: 'deleted' }, 'status'],
    [{ sort: 'rating' }, 'sort'],
    [{ order: 'up' }, 'order'],
  ])('rejects %o', (page, message) =>
    expect(() => validateVenuePage(page as never)).toThrow(message));
});
