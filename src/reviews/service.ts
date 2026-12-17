import { Tx, withTransaction } from '../shared/tx';
import { ConflictError, ForbiddenError, NotFoundError, ValidationError } from '../shared/errors';
import { CreateReviewInput, EditReviewInput, validateCreate, validateEdit } from './validators';

async function activeUser(tx: Tx, userId: number) {
  const user = await tx.orm.public.Users.where({ userId }).first();
  if (!user) throw new NotFoundError(`Користувача ${userId} не знайдено`);
  if (await tx.orm.public.UserDeletion.where({ userId }).first()) throw new ForbiddenError(`Користувач ${userId} видалений`);
  return user;
}

export async function createReviewWithPhotos(input: CreateReviewInput) {
  validateCreate(input);

  return withTransaction(async (tx) => {
    const venue = await tx.orm.public.Venue.where({ venueId: input.venueId }).first();
    if (!venue) throw new NotFoundError(`Заклад ${input.venueId} не знайдено`);
    if (venue.status !== 'approved') throw new ValidationError(`Заклад ${input.venueId} ще не схвалений`);
    await activeUser(tx, input.userId);

    const now = new Date();
    const review = await tx.orm.public.Review.create({
      venueId: input.venueId, userId: input.userId, rating: input.rating,
      text: input.text.trim(), visitedOn: input.visitedOn, createdAt: now, updatedAt: now,
    });
    const reviewId = review.reviewId;

    const photos = input.photoUrls.length
      ? await tx.orm.public.Photo.createAll(input.photoUrls.map((url) => ({ uploadedBy: input.userId, url, createdAt: now })))
      : [];
    if (photos.length)
      await tx.orm.public.PhotoReview.createAll(photos.map((p) => ({ photoId: p.photoId, reviewId })));

    return { ...review, photos };
  });
}

export async function editReview(input: EditReviewInput) {
  validateEdit(input);

  return withTransaction(async (tx) => {
    const review = await tx.orm.public.Review.where({ reviewId: input.reviewId }).first();
    if (!review) throw new NotFoundError(`Відгук ${input.reviewId} не знайдено`);
    if (review.userId !== input.userId) throw new ForbiddenError('Редагувати відгук може лише автор');
    if (review.status === 'hidden') throw new ForbiddenError('Відгук приховано модератором');
    await activeUser(tx, input.userId);

    const data: { rating?: number; text?: string; visitedOn?: string; updatedAt: Date } = { updatedAt: new Date() };
    if (input.rating !== undefined) data.rating = input.rating;
    if (input.text !== undefined) data.text = input.text.trim();
    if (input.visitedOn !== undefined) data.visitedOn = input.visitedOn;

    const changed = await tx.orm.public.Review
      .where({ reviewId: input.reviewId, updatedAt: input.expectedUpdatedAt })
      .updateAndCount(data);
    if (changed === 0) throw new ConflictError(`Відгук ${input.reviewId} вже змінили, оновіть його і спробуйте ще раз`);

    return tx.orm.public.Review.where({ reviewId: input.reviewId }).first();
  });
}

export async function deleteReview(input: { reviewId: number; userId: number }) {
  return withTransaction(async (tx) => {
    const actor = await activeUser(tx, input.userId);
    const review = await tx.orm.public.Review.where({ reviewId: input.reviewId }).forUpdate().first();
    if (!review) throw new NotFoundError(`Відгук ${input.reviewId} не знайдено`);
    if (review.userId !== actor.userId && actor.role === 'user')
      throw new ForbiddenError('Видалити відгук може лише автор або модератор');
    const reviewId = review.reviewId;

    const commentIds = (await tx.orm.public.ReviewComment.where({ reviewId }).all()).map((c) => c.reviewCommentId);
    const reportIds = (await tx.orm.public.ReportReview.where({ reviewId }).all()).map((r) => r.reportId);
    if (commentIds.length)
      reportIds.push(...(await tx.orm.public.ReportComment.where((r) => r.commentId.in(commentIds)).all()).map((r) => r.reportId));
    const photoIds = (await tx.orm.public.PhotoReview.where({ reviewId }).all()).map((p) => p.photoId);

    // спочатку скарги і фото, інакше тригер не дасть закомітити
    const reports = reportIds.length ? await tx.orm.public.Report.where((r) => r.reportId.in(reportIds)).deleteAndCount() : 0;
    const photos = photoIds.length ? await tx.orm.public.Photo.where((r) => r.photoId.in(photoIds)).deleteAndCount() : 0;
    await tx.orm.public.Review.where({ reviewId }).deleteAndCount();

    return { reviewId, comments: commentIds.length, photos, reports };
  });
}
