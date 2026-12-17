import { describe, it, expect } from 'vitest';
import { AppError, ConflictError, ValidationError, toAppError } from '../../src/shared/errors';

describe('toAppError, other cases', () => {
  it('23502 -> ValidationError', () =>
    expect(toAppError({ sqlState: '23502', message: 'null value in column "text"' })).toBeInstanceOf(ValidationError));

  it.each(['40001', '40P01'])('%s -> ConflictError', (sqlState) =>
    expect(toAppError({ sqlState, message: 'm' })).toBeInstanceOf(ConflictError));

  it('our own error is returned as is', () => {
    const e = new ConflictError('x');
    expect(toAppError(e)).toBe(e);
  });

  it('unknown Error stays the same', () => {
    const e = new Error('boom');
    expect(toAppError(e)).toBe(e);
  });

  it('a thrown string becomes a plain Error', () => {
    const e = toAppError('boom');
    expect(e).toBeInstanceOf(Error);
    expect(e).not.toBeInstanceOf(AppError);
    expect(e.message).toBe('boom');
  });
});
