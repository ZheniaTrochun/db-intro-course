import { Tx, withTransaction } from "../shared/tx";
import { ConflictError, ForbiddenError, NotFoundError } from "../shared/errors";
import {
  DeleteRejectedVenueInput,
  ModerateVenueInput,
  ProposeVenueInput,
  validateDeleteRejectedVenue,
  validateModeration,
  validateProposal,
} from "./validators";

export async function proposeVenue(input: ProposeVenueInput) {
  validateProposal(input);

  return withTransaction(async (tx) => {
    const city = await tx.orm.public.City.where({
      cityId: input.cityId,
    }).first();
    if (!city) throw new NotFoundError(`Місто ${input.cityId} не знайдено`);

    const venue = await tx.orm.public.Venue.create({
      cityId: input.cityId,
      createdBy: input.createdBy,
      name: input.name,
      description: input.description,
      address: input.address,
      latitude: input.latitude,
      longitude: input.longitude,
      phoneNumber: input.phone,
      website: input.website,
    });
    const venueId = venue.venueId;

    if (input.typeIds.length)
      await tx.orm.public.VenueTypeAssignment.createAll(
        input.typeIds.map((venueTypeId) => ({ venueId, venueTypeId })),
      );
    if (input.featureIds.length)
      await tx.orm.public.VenueFeature.createAll(
        input.featureIds.map((featureId) => ({ venueId, featureId })),
      );
    if (input.hours.length)
      await tx.orm.public.WorkingHours.createAll(
        input.hours.map((h) => ({ venueId, ...h })),
      );
    if (input.menu.length)
      await tx.orm.public.MenuItem.createAll(
        input.menu.map((m) => ({ venueId, ...m })),
      );

    return tx.orm.public.Venue.where({ venueId })
      .include("menuItems")
      .include("workingHours")
      .first();
  });
}

async function assertVenueModerator(tx: Tx, moderatorId: number) {
  const moderator = await tx.orm.public.Users.where({
    userId: moderatorId,
  }).first();
  if (!moderator)
    throw new NotFoundError(`Користувача ${moderatorId} не знайдено`);
  if (await tx.orm.public.UserDeletion.where({ userId: moderatorId }).first())
    throw new ForbiddenError(`Користувач ${moderatorId} видалений`);
  if (moderator.role !== "moderator" && moderator.role !== "admin")
    throw new ForbiddenError(
      "Модерувати заклади може лише модератор або адміністратор",
    );
  return moderator;
}

export async function moderateVenue(input: ModerateVenueInput) {
  validateModeration(input);

  return withTransaction(async (tx) => {
    await assertVenueModerator(tx, input.moderatorId);
    const venue = await tx.orm.public.Venue.where({ venueId: input.venueId })
      .forUpdate()
      .first();
    if (!venue) throw new NotFoundError(`Заклад ${input.venueId} не знайдено`);
    if (venue.status !== "pending")
      throw new ConflictError(`Заклад ${input.venueId} уже промодеровано`);

    const status =
      input.action === "approve"
        ? "approved"
        : input.action === "reject"
          ? "rejected"
          : "pending";
    const action = input.action;

    if (status !== venue.status) {
      await tx.orm.public.Venue.where({
        venueId: input.venueId,
        status: "pending",
      }).updateAndCount({ status });
    }
    const created = await tx.orm.public.ModerationAction.create({
      venueId: input.venueId,
      moderatorId: input.moderatorId,
      action,
      note: input.note?.trim() ?? "",
    });
    const venueResult = await tx.orm.public.Venue.where({
      venueId: input.venueId,
    }).first();
    return venueResult
      ? { ...venueResult, moderationAction: created }
      : venueResult;
  });
}

export async function deleteRejectedVenue(
  input: DeleteRejectedVenueInput | number,
  moderatorId?: number,
) {
  const normalized =
    typeof input === "number" ? { venueId: input, moderatorId } : input;
  validateDeleteRejectedVenue(normalized);

  return withTransaction(async (tx) => {
    if (normalized.moderatorId !== undefined)
      await assertVenueModerator(tx, normalized.moderatorId);

    const venue = await tx.orm.public.Venue.where({
      venueId: normalized.venueId,
    })
      .forUpdate()
      .first();
    if (!venue)
      throw new NotFoundError(`Заклад ${normalized.venueId} не знайдено`);
    if (venue.status !== "rejected")
      throw new ConflictError(`Видаляти можна лише відхилений заклад`);

    const photoIds = (
      await tx.orm.public.PhotoVenue.where({
        venueId: normalized.venueId,
      }).all()
    ).map((p) => p.photoId);
    const reviewIds = (
      await tx.orm.public.Review.where({ venueId: normalized.venueId }).all()
    ).map((r) => r.reviewId);
    if (reviewIds.length) {
      photoIds.push(
        ...(
          await tx.orm.public.PhotoReview.where((p) =>
            p.reviewId.in(reviewIds),
          ).all()
        ).map((p) => p.photoId),
      );
    }
    const reportIds = (
      await tx.orm.public.ReportVenue.where({
        venueId: normalized.venueId,
      }).all()
    ).map((r) => r.reportId);
    if (reviewIds.length) {
      reportIds.push(
        ...(
          await tx.orm.public.ReportReview.where((r) =>
            r.reviewId.in(reviewIds),
          ).all()
        ).map((r) => r.reportId),
      );
      const commentIds = (
        await tx.orm.public.ReviewComment.where((c) =>
          c.reviewId.in(reviewIds),
        ).all()
      ).map((c) => c.reviewCommentId);
      if (commentIds.length) {
        reportIds.push(
          ...(
            await tx.orm.public.ReportComment.where((r) =>
              r.commentId.in(commentIds),
            ).all()
          ).map((r) => r.reportId),
        );
      }
    }

    await tx.orm.public.PhotoVenue.where({
      venueId: normalized.venueId,
    }).deleteAndCount();
    if (reviewIds.length)
      await tx.orm.public.PhotoReview.where((p) =>
        p.reviewId.in(reviewIds),
      ).deleteAndCount();
    await tx.orm.public.ReportVenue.where({
      venueId: normalized.venueId,
    }).deleteAndCount();
    if (reviewIds.length)
      await tx.orm.public.ReportReview.where((r) =>
        r.reviewId.in(reviewIds),
      ).deleteAndCount();
    const commentIds = reviewIds.length
      ? (
          await tx.orm.public.ReviewComment.where((c) =>
            c.reviewId.in(reviewIds),
          ).all()
        ).map((c) => c.reviewCommentId)
      : [];
    if (commentIds.length)
      await tx.orm.public.ReportComment.where((r) =>
        r.commentId.in(commentIds),
      ).deleteAndCount();
    const photos = photoIds.length
      ? await tx.orm.public.Photo.where((p) =>
          p.photoId.in(photoIds),
        ).deleteAndCount()
      : 0;
    const reports = reportIds.length
      ? await tx.orm.public.Report.where((r) =>
          r.reportId.in(reportIds),
        ).deleteAndCount()
      : 0;
    await tx.orm.public.Venue.where({
      venueId: normalized.venueId,
    }).deleteAndCount();

    return { venueId: normalized.venueId, photos, reports };
  });
}

export const approveVenue = moderateVenue;
export const rejectVenue = moderateVenue;
