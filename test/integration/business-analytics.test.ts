import { describe, expect, it } from 'vitest';
import { promotionCtrByVenue } from '../../src/business';
import { ValidationError } from '../../src/shared/errors';
import { useCleanDb } from '../helpers/db';
import { createPromotionRow, createPromotionStat, createVenue } from '../helpers/factories';

useCleanDb();

describe('promotionCtrByVenue', () => {
  it('sums stats per venue, computes CTR and ranks; HAVING drops small venues; pending venues excluded', async () => {
    const a = await createVenue({ status: 'approved' });
    const b = await createVenue({ status: 'approved' });
    const small = await createVenue({ status: 'approved' });
    const pending = await createVenue({ status: 'pending' });

    const a1 = await createPromotionRow({ venueId: a });
    const a2 = await createPromotionRow({ venueId: a });
    await createPromotionStat({ promotionId: a1, impressions: 600, clicks: 50 });
    await createPromotionStat({ promotionId: a2, impressions: 400, clicks: 50 });

    const b1 = await createPromotionRow({ venueId: b });
    await createPromotionStat({ promotionId: b1, impressions: 200, clicks: 40 });

    const s1 = await createPromotionRow({ venueId: small });
    await createPromotionStat({ promotionId: s1, impressions: 50, clicks: 25 });

    const p1 = await createPromotionRow({ venueId: pending });
    await createPromotionStat({ promotionId: p1, impressions: 1000, clicks: 900 });

    const res = await promotionCtrByVenue();
    expect(res.map((r) => r.venue_id)).toEqual([b, a]);
    expect(res[0]).toMatchObject({ impressions: 200, clicks: 40, ctr: 0.2, ctr_rank: 1 });
    expect(res[1]).toMatchObject({ impressions: 1000, clicks: 100, ctr: 0.1, ctr_rank: 2 });
  });

  it('zero impressions do not divide by zero (threshold 0), ranked last; equal CTR shares a rank', async () => {
    const zero = await createVenue({ status: 'approved' });
    const x = await createVenue({ status: 'approved' });
    const y = await createVenue({ status: 'approved' });

    const z1 = await createPromotionRow({ venueId: zero });
    await createPromotionStat({ promotionId: z1, impressions: 0, clicks: 0 });
    const x1 = await createPromotionRow({ venueId: x });
    await createPromotionStat({ promotionId: x1, impressions: 100, clicks: 10 });
    const y1 = await createPromotionRow({ venueId: y });
    await createPromotionStat({ promotionId: y1, impressions: 200, clicks: 20 });

    const res = await promotionCtrByVenue(0);
    expect(res).toHaveLength(3);
    expect(res.map((r) => r.ctr_rank)).toEqual([1, 1, 3]);
    expect(res[2]).toMatchObject({ venue_id: zero, impressions: 0, clicks: 0, ctr: 0 });
  });

  it('VALIDATION: negative threshold; empty result without data', async () => {
    await expect(promotionCtrByVenue(-1)).rejects.toBeInstanceOf(ValidationError);
    expect(await promotionCtrByVenue()).toEqual([]);
  });
});