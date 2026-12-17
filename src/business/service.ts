import { Temporal } from 'temporal-polyfill';
import { Tx, withTransaction } from '../shared/tx';
import { ConflictError, ForbiddenError, NotFoundError } from '../shared/errors';
import { ApproveClaimInput, CreatePromotionInput, validateApproveClaim, validatePromotionInput, validateUserId } from './validators';

export async function assertActiveUser(tx: Tx, userId: number) {
  const user = await tx.orm.public.Users.where({ userId }).first();
  if (!user) throw new NotFoundError(`Користувача ${userId} не знайдено`);
  if (await tx.orm.public.UserDeletion.where({ userId }).first())
    throw new ForbiddenError(`Користувач ${userId} видалений`);
  return user;
}

export async function createPromotion(input: CreatePromotionInput) {
  validatePromotionInput(input);

  return withTransaction(async (tx) => {
    const venue = await tx.orm.public.Venue.where({ venueId: input.venueId }).first();
    if (!venue) throw new NotFoundError(`Заклад ${input.venueId} не знайдено`);
    await assertActiveUser(tx, input.userId);

    const staff = await tx.orm.public.VenueStaff
      .where({ venueId: input.venueId, userId: input.userId })
      .first();
    if (!staff) throw new ForbiddenError('Кампанії може створювати лише власник або менеджер закладу');

    const promotion = await tx.orm.public.Promotion.create({
      venueId: input.venueId,
      createdBy: input.userId,
      _type: input.type ?? 'featured',
      title: input.title.trim(),
      description: input.description.trim(),
      imageUrl: input.imageUrl,
      startsAt: input.startsAt,
      endsAt: input.endsAt,
    });

    const stat = await tx.orm.public.PromotionStat.create({
      promotionId: promotion.promotionId,
      statDate: Temporal.Now.plainDateISO('Europe/Kyiv').toString(),
      impressions: 0,
      clicks: 0,
    });

    return { ...promotion, stats: [stat] };
  });
}

export async function approveVenueClaim(input: ApproveClaimInput) {
  validateApproveClaim(input);

  return withTransaction(async (tx) => {
    const claim = await tx.orm.public.VenueClaim
      .where({ venueClaimId: input.claimId })
      .forUpdate()
      .first();
    if (!claim) throw new NotFoundError(`Заявку ${input.claimId} не знайдено`);
    if (claim.status !== 'pending') throw new ConflictError(`Заявку ${input.claimId} уже оброблено`);

    const reviewer = await assertActiveUser(tx, input.reviewerId);
    if (reviewer.role === 'user') throw new ForbiddenError('Заявки обробляє лише модератор або адміністратор');

    const now = new Date();

    await tx.orm.public.VenueClaim.where({ venueClaimId: claim.venueClaimId }).updateAndCount({
      status: 'approved',
      reviewedBy: input.reviewerId,
      reviewedAt: now,
      reviewNote: input.note?.trim() || null,
    });

    const existing = await tx.orm.public.VenueStaff
      .where({ venueId: claim.venueId, userId: claim.claimantId })
      .first();
    if (existing) {
      await tx.orm.public.VenueStaff
        .where({ venueId: claim.venueId, userId: claim.claimantId })
        .updateAndCount({ role: 'owner' });
    } else {
      await tx.orm.public.VenueStaff.create({
        venueId: claim.venueId, userId: claim.claimantId,
        role: 'owner', addedBy: input.reviewerId, addedAt: now,
      });
    }

    const rejectedClaims = await tx.orm.public.VenueClaim
      .where({ venueId: claim.venueId, status: 'pending' })
      .updateAndCount({
        status: 'rejected',
        reviewedBy: input.reviewerId,
        reviewedAt: now,
        reviewNote: 'Заклад передано іншому заявнику',
      });

    const approved = await tx.orm.public.VenueClaim.where({ venueClaimId: claim.venueClaimId }).first();
    return { claim: approved, ownerId: claim.claimantId, rejectedClaims };
  });
}

export async function softDeleteUser(userId: number) {
  validateUserId(userId);

  return withTransaction(async (tx) => {
    const user = await tx.orm.public.Users.where({ userId }).first();
    if (!user) throw new NotFoundError(`Користувача ${userId} не знайдено`);

    const deletion = await tx.orm.public.UserDeletion.create({ userId, deletedAt: new Date() });
    return { userId, deletedAt: deletion.deletedAt };
  });
}