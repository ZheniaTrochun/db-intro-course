#!/usr/bin/env -S node
import type { Contract as End } from '../../snapshots/3f5dd41f7678ad0d6e8b59d6990e8d0ca2048ad852715fbb0394e72d7fa31824/contract';
import endContract from '../../snapshots/3f5dd41f7678ad0d6e8b59d6990e8d0ca2048ad852715fbb0394e72d7fa31824/contract.json' with { type: 'json' };
import {
  Migration,
  MigrationCLI,
  checkExpression,
  col,
  fn,
  lit,
  primaryKey,
  sql,
} from '@prisma/orm-postgres/migration';

export default class M extends Migration<never, End> {
  override readonly endContractJson = endContract;

  override get operations() {
    return [
      this.createSchema({ schema: 'public' }),
      this.createNativeEnumType({
        schema: 'public',
        typeName: 'moderation_action_action',
        members: ['approve', 'reject', 'request_changes'],
      }),
      this.createNativeEnumType({
        schema: 'public',
        typeName: 'promotion_status',
        members: ['draft', 'pending', 'active', 'ended', 'rejected'],
      }),
      this.createNativeEnumType({
        schema: 'public',
        typeName: 'promotion_type',
        members: ['featured', 'offer'],
      }),
      this.createNativeEnumType({
        schema: 'public',
        typeName: 'report_status',
        members: ['open', 'resolved', 'dismissed'],
      }),
      this.createNativeEnumType({
        schema: 'public',
        typeName: 'review_status',
        members: ['visible', 'hidden'],
      }),
      this.createNativeEnumType({
        schema: 'public',
        typeName: 'user_role',
        members: ['user', 'moderator', 'admin'],
      }),
      this.createNativeEnumType({
        schema: 'public',
        typeName: 'venue_claim_status',
        members: ['pending', 'approved', 'rejected'],
      }),
      this.createNativeEnumType({
        schema: 'public',
        typeName: 'venue_staff_role',
        members: ['owner', 'manager'],
      }),
      this.createNativeEnumType({
        schema: 'public',
        typeName: 'venue_status',
        members: ['pending', 'approved', 'rejected'],
      }),
      this.createTable({
        schema: 'public',
        table: 'city',
        columns: [
          col('city_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('name', 'character varying(255)', {
            notNull: true,
            codecRef: { codecId: 'sql/varchar@1', typeParams: { length: 255 } },
          }),
          col('region', 'character varying(255)', {
            notNull: true,
            codecRef: { codecId: 'sql/varchar@1', typeParams: { length: 255 } },
          }),
        ],
        constraints: [primaryKey(['city_id'], { name: 'city_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'feature',
        columns: [
          col('feature_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('name', 'character varying(255)', {
            notNull: true,
            codecRef: { codecId: 'sql/varchar@1', typeParams: { length: 255 } },
          }),
        ],
        constraints: [primaryKey(['feature_id'], { name: 'feature_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'menu_item',
        columns: [
          col('description', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('is_available', 'bool', {
            notNull: true,
            default: lit(true),
            codecRef: { codecId: 'pg/bool@1' },
          }),
          col('menu_item_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('name', 'character varying(255)', {
            notNull: true,
            codecRef: { codecId: 'sql/varchar@1', typeParams: { length: 255 } },
          }),
          col('price', 'numeric(10,2)', {
            notNull: true,
            codecRef: { codecId: 'pg/numeric@1', typeParams: { precision: 10, scale: 2 } },
          }),
          col('venue_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [
          primaryKey(['menu_item_id'], { name: 'menu_item_pkey' }),
          checkExpression('menu_item_price_check', sql`(price >= (0)::numeric)`),
        ],
      }),
      this.createTable({
        schema: 'public',
        table: 'moderation_action',
        columns: [
          col('action', '"moderation_action_action"', {
            notNull: true,
            codecRef: {
              codecId: 'pg/enum@1',
              typeParams: { typeName: 'moderation_action_action' },
            },
          }),
          col('created_at', 'timestamptz(6)', {
            notNull: true,
            default: fn(sql`now()`),
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('moderation_action_id', 'SERIAL', {
            notNull: true,
            codecRef: { codecId: 'pg/int4@1' },
          }),
          col('moderator_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('note', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('venue_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['moderation_action_id'], { name: 'moderation_action_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'photo',
        columns: [
          col('created_at', 'timestamptz(6)', {
            notNull: true,
            default: fn(sql`now()`),
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('photo_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('uploaded_by', 'int4', { codecRef: { codecId: 'pg/int4@1' } }),
          col('url', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
        ],
        constraints: [primaryKey(['photo_id'], { name: 'photo_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'photo_review',
        columns: [
          col('photo_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('review_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['photo_id'], { name: 'photo_review_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'photo_venue',
        columns: [
          col('photo_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('venue_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['photo_id'], { name: 'photo_venue_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'promotion',
        columns: [
          col('created_by', 'int4', { codecRef: { codecId: 'pg/int4@1' } }),
          col('description', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('ends_at', 'timestamptz(6)', {
            notNull: true,
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('image_url', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('promotion_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('review_note', 'text', { codecRef: { codecId: 'pg/text@1' } }),
          col('reviewed_at', 'timestamptz(6)', {
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('reviewed_by', 'int4', { codecRef: { codecId: 'pg/int4@1' } }),
          col('starts_at', 'timestamptz(6)', {
            notNull: true,
            default: fn(sql`now()`),
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('status', '"promotion_status"', {
            notNull: true,
            default: lit('draft'),
            codecRef: { codecId: 'pg/enum@1', typeParams: { typeName: 'promotion_status' } },
          }),
          col('title', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('type', '"promotion_type"', {
            notNull: true,
            default: lit('featured'),
            codecRef: { codecId: 'pg/enum@1', typeParams: { typeName: 'promotion_type' } },
          }),
          col('venue_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [
          primaryKey(['promotion_id'], { name: 'promotion_pkey' }),
          checkExpression('chk_promotion_dates', sql`(ends_at >= starts_at)`),
        ],
      }),
      this.createTable({
        schema: 'public',
        table: 'promotion_stat',
        columns: [
          col('clicks', 'int4', {
            notNull: true,
            default: lit(0),
            codecRef: { codecId: 'pg/int4@1' },
          }),
          col('impressions', 'int4', {
            notNull: true,
            default: lit(0),
            codecRef: { codecId: 'pg/int4@1' },
          }),
          col('promotion_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('promotion_stat_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('stat_date', 'date', { notNull: true, codecRef: { codecId: 'pg/date-string@1' } }),
        ],
        constraints: [
          primaryKey(['promotion_stat_id'], { name: 'promotion_stat_pkey' }),
          checkExpression('chk_promotion_stat_clicks', sql`(clicks <= impressions)`),
          checkExpression('promotion_stat_clicks_check', sql`(clicks >= 0)`),
          checkExpression('promotion_stat_impressions_check', sql`(impressions >= 0)`),
        ],
      }),
      this.createTable({
        schema: 'public',
        table: 'report',
        columns: [
          col('created_at', 'timestamptz(6)', {
            notNull: true,
            default: fn(sql`now()`),
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('handled_by', 'int4', { codecRef: { codecId: 'pg/int4@1' } }),
          col('reason', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('report_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('reporter_id', 'int4', { codecRef: { codecId: 'pg/int4@1' } }),
          col('status', '"report_status"', {
            notNull: true,
            default: lit('open'),
            codecRef: { codecId: 'pg/enum@1', typeParams: { typeName: 'report_status' } },
          }),
        ],
        constraints: [primaryKey(['report_id'], { name: 'report_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'report_comment',
        columns: [
          col('comment_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('report_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['report_id'], { name: 'report_comment_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'report_review',
        columns: [
          col('report_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('review_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['report_id'], { name: 'report_review_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'report_venue',
        columns: [
          col('report_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('venue_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['report_id'], { name: 'report_venue_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'review',
        columns: [
          col('created_at', 'timestamptz(6)', {
            notNull: true,
            default: fn(sql`now()`),
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('rating', 'int2', { notNull: true, codecRef: { codecId: 'pg/int2@1' } }),
          col('review_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('status', '"review_status"', {
            notNull: true,
            default: lit('visible'),
            codecRef: { codecId: 'pg/enum@1', typeParams: { typeName: 'review_status' } },
          }),
          col('text', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('updated_at', 'timestamptz(6)', {
            notNull: true,
            default: fn(sql`now()`),
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('user_id', 'int4', { codecRef: { codecId: 'pg/int4@1' } }),
          col('venue_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('visited_on', 'date', { notNull: true, codecRef: { codecId: 'pg/date-string@1' } }),
        ],
        constraints: [
          primaryKey(['review_id'], { name: 'review_pkey' }),
          checkExpression('review_rating_check', sql`((rating >= 1) AND (rating <= 10))`),
        ],
      }),
      this.createTable({
        schema: 'public',
        table: 'review_comment',
        columns: [
          col('created_at', 'timestamptz(6)', {
            notNull: true,
            default: fn(sql`now()`),
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('is_official', 'bool', {
            notNull: true,
            default: lit(false),
            codecRef: { codecId: 'pg/bool@1' },
          }),
          col('parent_comment_id', 'int4', { codecRef: { codecId: 'pg/int4@1' } }),
          col('review_comment_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('review_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('text', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('user_id', 'int4', { codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['review_comment_id'], { name: 'review_comment_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'user_deletion',
        columns: [
          col('deleted_at', 'timestamptz(6)', {
            notNull: true,
            default: fn(sql`now()`),
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('user_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['user_id'], { name: 'user_deletion_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'user_favorite',
        columns: [
          col('created_at', 'timestamptz(6)', {
            notNull: true,
            default: fn(sql`now()`),
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('user_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('venue_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['user_id', 'venue_id'], { name: 'user_favorite_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'users',
        columns: [
          col('avatar_url', 'text', { codecRef: { codecId: 'pg/text@1' } }),
          col('created_at', 'timestamptz(6)', {
            notNull: true,
            default: fn(sql`now()`),
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('display_name', 'character varying(50)', {
            notNull: true,
            codecRef: { codecId: 'sql/varchar@1', typeParams: { length: 50 } },
          }),
          col('email', 'character varying(254)', {
            notNull: true,
            codecRef: { codecId: 'sql/varchar@1', typeParams: { length: 254 } },
          }),
          col('pass_hash', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('role', '"user_role"', {
            notNull: true,
            default: lit('user'),
            codecRef: { codecId: 'pg/enum@1', typeParams: { typeName: 'user_role' } },
          }),
          col('user_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['user_id'], { name: 'users_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'venue',
        columns: [
          col('address', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('city_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('created_at', 'timestamptz(6)', {
            notNull: true,
            default: fn(sql`now()`),
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('created_by', 'int4', { codecRef: { codecId: 'pg/int4@1' } }),
          col('description', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('latitude', 'float8', { notNull: true, codecRef: { codecId: 'pg/float8@1' } }),
          col('longitude', 'float8', { notNull: true, codecRef: { codecId: 'pg/float8@1' } }),
          col('name', 'character varying(255)', {
            notNull: true,
            codecRef: { codecId: 'sql/varchar@1', typeParams: { length: 255 } },
          }),
          col('phone_number', 'character varying(20)', {
            notNull: true,
            codecRef: { codecId: 'sql/varchar@1', typeParams: { length: 20 } },
          }),
          col('status', '"venue_status"', {
            notNull: true,
            default: lit('pending'),
            codecRef: { codecId: 'pg/enum@1', typeParams: { typeName: 'venue_status' } },
          }),
          col('venue_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('website', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
        ],
        constraints: [
          primaryKey(['venue_id'], { name: 'venue_pkey' }),
          checkExpression(
            'venue_latitude_check',
            sql`((latitude >= ('-90'::integer)::double precision) AND (latitude <= (90)::double precision))`,
          ),
          checkExpression(
            'venue_longitude_check',
            sql`((longitude >= ('-180'::integer)::double precision) AND (longitude <= (180)::double precision))`,
          ),
        ],
      }),
      this.createTable({
        schema: 'public',
        table: 'venue_claim',
        columns: [
          col('claimant_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('contact_info', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('created_at', 'timestamptz(6)', {
            notNull: true,
            default: fn(sql`now()`),
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('evidence', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('review_note', 'text', { codecRef: { codecId: 'pg/text@1' } }),
          col('reviewed_at', 'timestamptz(6)', {
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('reviewed_by', 'int4', { codecRef: { codecId: 'pg/int4@1' } }),
          col('status', '"venue_claim_status"', {
            notNull: true,
            default: lit('pending'),
            codecRef: { codecId: 'pg/enum@1', typeParams: { typeName: 'venue_claim_status' } },
          }),
          col('venue_claim_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('venue_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['venue_claim_id'], { name: 'venue_claim_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'venue_feature',
        columns: [
          col('feature_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('venue_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['venue_id', 'feature_id'], { name: 'venue_feature_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'venue_staff',
        columns: [
          col('added_at', 'timestamptz(6)', {
            notNull: true,
            default: fn(sql`now()`),
            codecRef: { codecId: 'pg/timestamptz-date@1', typeParams: { precision: 6 } },
          }),
          col('added_by', 'int4', { codecRef: { codecId: 'pg/int4@1' } }),
          col('role', '"venue_staff_role"', {
            notNull: true,
            codecRef: { codecId: 'pg/enum@1', typeParams: { typeName: 'venue_staff_role' } },
          }),
          col('user_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('venue_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['venue_id', 'user_id'], { name: 'venue_staff_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'venue_type',
        columns: [
          col('name', 'character varying(255)', {
            notNull: true,
            codecRef: { codecId: 'sql/varchar@1', typeParams: { length: 255 } },
          }),
          col('venue_type_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['venue_type_id'], { name: 'venue_type_pkey' })],
      }),
      this.createTable({
        schema: 'public',
        table: 'venue_type_assignment',
        columns: [
          col('venue_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('venue_type_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [
          primaryKey(['venue_id', 'venue_type_id'], { name: 'venue_type_assignment_pkey' }),
        ],
      }),
      this.createTable({
        schema: 'public',
        table: 'working_hours',
        columns: [
          col('closes_at', 'time', { notNull: true, codecRef: { codecId: 'pg/time-string@1' } }),
          col('opens_at', 'time', { notNull: true, codecRef: { codecId: 'pg/time-string@1' } }),
          col('venue_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('weekday', 'int2', { notNull: true, codecRef: { codecId: 'pg/int2@1' } }),
          col('working_hours_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [
          primaryKey(['working_hours_id'], { name: 'working_hours_pkey' }),
          checkExpression('working_hours_weekday_check', sql`((weekday >= 1) AND (weekday <= 7))`),
        ],
      }),
      this.addUnique({
        schema: 'public',
        table: 'feature',
        constraint: 'feature_name_key',
        columns: ['name'],
      }),
      this.addUnique({
        schema: 'public',
        table: 'promotion_stat',
        constraint: 'uq_promotion_stat_promotion_date',
        columns: ['promotion_id', 'stat_date'],
      }),
      this.addUnique({
        schema: 'public',
        table: 'review',
        constraint: 'uq_review_venue_user',
        columns: ['venue_id', 'user_id'],
      }),
      this.addUnique({
        schema: 'public',
        table: 'users',
        constraint: 'users_email_key',
        columns: ['email'],
      }),
      this.addUnique({
        schema: 'public',
        table: 'venue_type',
        constraint: 'venue_type_name_key',
        columns: ['name'],
      }),
      this.addUnique({
        schema: 'public',
        table: 'working_hours',
        constraint: 'uq_working_hours_venue_weekday',
        columns: ['venue_id', 'weekday'],
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'menu_item',
        foreignKey: {
          name: 'fk_menu_item_venue',
          columns: ['venue_id'],
          references: { schema: 'public', table: 'venue', columns: ['venue_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'moderation_action',
        foreignKey: {
          name: 'fk_moderation_action_moderator',
          columns: ['moderator_id'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'restrict',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'moderation_action',
        foreignKey: {
          name: 'fk_moderation_action_venue',
          columns: ['venue_id'],
          references: { schema: 'public', table: 'venue', columns: ['venue_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'photo',
        foreignKey: {
          name: 'fk_photo_uploaded_by',
          columns: ['uploaded_by'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'setNull',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'photo_review',
        foreignKey: {
          name: 'fk_photo_review',
          columns: ['review_id'],
          references: { schema: 'public', table: 'review', columns: ['review_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'photo_review',
        foreignKey: {
          name: 'fk_photo_review_photo',
          columns: ['photo_id'],
          references: { schema: 'public', table: 'photo', columns: ['photo_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'photo_venue',
        foreignKey: {
          name: 'fk_photo_venue',
          columns: ['venue_id'],
          references: { schema: 'public', table: 'venue', columns: ['venue_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'photo_venue',
        foreignKey: {
          name: 'fk_photo_venue_photo',
          columns: ['photo_id'],
          references: { schema: 'public', table: 'photo', columns: ['photo_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'promotion',
        foreignKey: {
          name: 'fk_promotion_created_by',
          columns: ['created_by'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'setNull',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'promotion',
        foreignKey: {
          name: 'fk_promotion_reviewed_by',
          columns: ['reviewed_by'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'setNull',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'promotion',
        foreignKey: {
          name: 'fk_promotion_venue',
          columns: ['venue_id'],
          references: { schema: 'public', table: 'venue', columns: ['venue_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'promotion_stat',
        foreignKey: {
          name: 'fk_promotion_stat_promotion',
          columns: ['promotion_id'],
          references: { schema: 'public', table: 'promotion', columns: ['promotion_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'report',
        foreignKey: {
          name: 'fk_report_handled_by',
          columns: ['handled_by'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'setNull',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'report',
        foreignKey: {
          name: 'fk_report_reporter',
          columns: ['reporter_id'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'setNull',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'report_comment',
        foreignKey: {
          name: 'fk_report_comment',
          columns: ['comment_id'],
          references: { schema: 'public', table: 'review_comment', columns: ['review_comment_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'report_comment',
        foreignKey: {
          name: 'fk_report_comment_report',
          columns: ['report_id'],
          references: { schema: 'public', table: 'report', columns: ['report_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'report_review',
        foreignKey: {
          name: 'fk_report_review',
          columns: ['review_id'],
          references: { schema: 'public', table: 'review', columns: ['review_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'report_review',
        foreignKey: {
          name: 'fk_report_review_report',
          columns: ['report_id'],
          references: { schema: 'public', table: 'report', columns: ['report_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'report_venue',
        foreignKey: {
          name: 'fk_report_venue',
          columns: ['venue_id'],
          references: { schema: 'public', table: 'venue', columns: ['venue_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'report_venue',
        foreignKey: {
          name: 'fk_report_venue_report',
          columns: ['report_id'],
          references: { schema: 'public', table: 'report', columns: ['report_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'review',
        foreignKey: {
          name: 'fk_review_user',
          columns: ['user_id'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'setNull',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'review',
        foreignKey: {
          name: 'fk_review_venue',
          columns: ['venue_id'],
          references: { schema: 'public', table: 'venue', columns: ['venue_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'review_comment',
        foreignKey: {
          name: 'fk_review_comment_parent',
          columns: ['parent_comment_id'],
          references: { schema: 'public', table: 'review_comment', columns: ['review_comment_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'review_comment',
        foreignKey: {
          name: 'fk_review_comment_review',
          columns: ['review_id'],
          references: { schema: 'public', table: 'review', columns: ['review_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'review_comment',
        foreignKey: {
          name: 'fk_review_comment_user',
          columns: ['user_id'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'setNull',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'user_deletion',
        foreignKey: {
          name: 'fk_user_deletion_user',
          columns: ['user_id'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'user_favorite',
        foreignKey: {
          name: 'fk_user_favorite_user',
          columns: ['user_id'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'user_favorite',
        foreignKey: {
          name: 'fk_user_favorite_venue',
          columns: ['venue_id'],
          references: { schema: 'public', table: 'venue', columns: ['venue_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'venue',
        foreignKey: {
          name: 'fk_venue_city',
          columns: ['city_id'],
          references: { schema: 'public', table: 'city', columns: ['city_id'] },
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'venue',
        foreignKey: {
          name: 'fk_venue_created_by',
          columns: ['created_by'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'setNull',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'venue_claim',
        foreignKey: {
          name: 'fk_venue_claim_claimant',
          columns: ['claimant_id'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'restrict',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'venue_claim',
        foreignKey: {
          name: 'fk_venue_claim_reviewed_by',
          columns: ['reviewed_by'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'setNull',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'venue_claim',
        foreignKey: {
          name: 'fk_venue_claim_venue',
          columns: ['venue_id'],
          references: { schema: 'public', table: 'venue', columns: ['venue_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'venue_feature',
        foreignKey: {
          name: 'fk_venue_feature_feature',
          columns: ['feature_id'],
          references: { schema: 'public', table: 'feature', columns: ['feature_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'venue_feature',
        foreignKey: {
          name: 'fk_venue_feature_venue',
          columns: ['venue_id'],
          references: { schema: 'public', table: 'venue', columns: ['venue_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'venue_staff',
        foreignKey: {
          name: 'fk_venue_staff_added_by',
          columns: ['added_by'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'setNull',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'venue_staff',
        foreignKey: {
          name: 'fk_venue_staff_user',
          columns: ['user_id'],
          references: { schema: 'public', table: 'users', columns: ['user_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'venue_staff',
        foreignKey: {
          name: 'fk_venue_staff_venue',
          columns: ['venue_id'],
          references: { schema: 'public', table: 'venue', columns: ['venue_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'venue_type_assignment',
        foreignKey: {
          name: 'fk_vta_type',
          columns: ['venue_type_id'],
          references: { schema: 'public', table: 'venue_type', columns: ['venue_type_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'venue_type_assignment',
        foreignKey: {
          name: 'fk_vta_venue',
          columns: ['venue_id'],
          references: { schema: 'public', table: 'venue', columns: ['venue_id'] },
          onDelete: 'cascade',
        },
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'working_hours',
        foreignKey: {
          name: 'fk_working_hours_venue',
          columns: ['venue_id'],
          references: { schema: 'public', table: 'venue', columns: ['venue_id'] },
          onDelete: 'cascade',
        },
      }),
    ];
  }
}

MigrationCLI.run(import.meta.url, M);
