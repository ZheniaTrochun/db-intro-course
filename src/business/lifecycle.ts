import { sql } from '../shared/sql';
import { withTransaction } from '../shared/tx';
import { ConflictError, ForbiddenError, NotFoundError, ValidationError } from '../shared/errors';
import { assertActiveUser } from './service';

export type ReviewDecision = 'approve' | 'reject';

export interface SubmitPromotionInput {
  promotionId: number;
  userId: number;
}

export interface ReviewPromotionInput {
  promotionId: number;
  reviewerId: number;
  decision: ReviewDecision;
  note?: string;
}

function checkId(value: number, name: string): void {
  if (!Number.isInteger(value) || value < 1) throw new ValidationError(`${name} must be a positive integer`);
}

export function validateSubmitPromotion(i: SubmitPromotionInput): void {
  checkId(i.promotionId, 'promotionId');
  checkId(i.userId, 'userId');
}

export function validateReviewPromotion(i: ReviewPromotionInput): void {
  checkId(i.promotionId, 'promotionId');
  checkId(i.reviewerId, 'reviewerId');
  if (i.decision !== 'approve' && i.decision !== 'reject')
    throw new ValidationError('Decision must be approve or reject');
  if (i.note !== undefined && typeof i.note !== 'string') throw new ValidationError('Note must be a string');
  if (i.decision === 'reject' && !i.note?.trim()) throw new ValidationError('Note is required when rejecting');
}

export async function submitPromotion(input: SubmitPromotionInput) {
  validateSubmitPromotion(input);

  return withTransaction(async (tx) => {
    const promotion = await tx.orm.public.Promotion
      .where({ promotionId: input.promotionId })
      .forUpdate()
      .first();
    if (!promotion) throw new NotFoundError(`Кампанію ${input.promotionId} не знайдено`);

    await assertActiveUser(tx, input.userId);
    const staff = await tx.orm.public.VenueStaff
      .where({ venueId: promotion.venueId, userId: input.userId })
      .first();
    if (!staff) throw new ForbiddenError('Кампанію відправляє лише власник або менеджер закладу');

    if (promotion.status !== 'draft')
      throw new ConflictError(`Кампанію ${input.promotionId} не можна відправити зі статусу ${promotion.status}`);

    await tx.orm.public.Promotion
      .where({ promotionId: input.promotionId })
      .updateAndCount({ status: 'pending' });

    return tx.orm.public.Promotion.where({ promotionId: input.promotionId }).first();
  });
}

export async function reviewPromotion(input: ReviewPromotionInput) {
  validateReviewPromotion(input);

  return withTransaction(async (tx) => {
    const promotion = await tx.orm.public.Promotion
      .where({ promotionId: input.promotionId })
      .forUpdate()
      .first();
    if (!promotion) throw new NotFoundError(`Кампанію ${input.promotionId} не знайдено`);
    if (promotion.status !== 'pending')
      throw new ConflictError(`Кампанію ${input.promotionId} не можна розглянути зі статусу ${promotion.status}`);

    const reviewer = await assertActiveUser(tx, input.reviewerId);
    if (reviewer.role === 'user') throw new ForbiddenError('Кампанії розглядає лише модератор або адміністратор');

    await tx.orm.public.Promotion
      .where({ promotionId: input.promotionId })
      .updateAndCount({
        status: input.decision === 'approve' ? 'active' : 'rejected',
        reviewedBy: input.reviewerId,
        reviewedAt: new Date(),
        reviewNote: input.note?.trim() || null,
      });

    return tx.orm.public.Promotion.where({ promotionId: input.promotionId }).first();
  });
}

export async function endExpiredPromotions(): Promise<number> {
  const [row] = await sql<{ n: number }>('SELECT end_expired_promotions() AS n');
  return row.n;
}