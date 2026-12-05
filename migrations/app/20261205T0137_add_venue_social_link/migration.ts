#!/usr/bin/env -S node
import type { Contract as End } from '../../snapshots/022063f01169158d46f52dc9bdedef14a0a953b7c8f707277fab19fbf4418e73/contract';
import endContract from '../../snapshots/022063f01169158d46f52dc9bdedef14a0a953b7c8f707277fab19fbf4418e73/contract.json' with { type: 'json' };
import type { Contract as Start } from '../../snapshots/3f5dd41f7678ad0d6e8b59d6990e8d0ca2048ad852715fbb0394e72d7fa31824/contract';
import startContract from '../../snapshots/3f5dd41f7678ad0d6e8b59d6990e8d0ca2048ad852715fbb0394e72d7fa31824/contract.json' with { type: 'json' };
import { Migration, MigrationCLI, col, primaryKey } from '@prisma/orm-postgres/migration';

export default class M extends Migration<Start, End> {
  override readonly startContractJson = startContract;
  override readonly endContractJson = endContract;

  override get operations() {
    return [
      this.createTable({
        schema: 'public',
        table: 'venue_social_link',
        columns: [
          col('link_id', 'SERIAL', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
          col('platform', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('url', 'text', { notNull: true, codecRef: { codecId: 'pg/text@1' } }),
          col('venue_id', 'int4', { notNull: true, codecRef: { codecId: 'pg/int4@1' } }),
        ],
        constraints: [primaryKey(['link_id'])],
      }),
      this.addUnique({
        schema: 'public',
        table: 'venue_social_link',
        constraint: 'venue_social_link_venue_id_platform_key',
        columns: ['venue_id', 'platform'],
      }),
      this.createIndex({
        schema: 'public',
        table: 'venue_social_link',
        index: 'venue_social_link_venue_id_idx_7506cf3f',
        columns: ['venue_id'],
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'venue_social_link',
        foreignKey: {
          name: 'venue_social_link_venue_id_fkey',
          columns: ['venue_id'],
          references: { schema: 'public', table: 'venue', columns: ['venue_id'] },
          onDelete: 'cascade',
        },
      }),
    ];
  }
}

MigrationCLI.run(import.meta.url, M);
