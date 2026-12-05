#!/usr/bin/env -S node
import type { Contract as Start } from '../../snapshots/022063f01169158d46f52dc9bdedef14a0a953b7c8f707277fab19fbf4418e73/contract';
import startContract from '../../snapshots/022063f01169158d46f52dc9bdedef14a0a953b7c8f707277fab19fbf4418e73/contract.json' with { type: 'json' };
import type { Contract as End } from '../../snapshots/9bd21bea6ee194675286ec94f0abd7cc47c8eced3fae40121ca2643487f5975e/contract';
import endContract from '../../snapshots/9bd21bea6ee194675286ec94f0abd7cc47c8eced3fae40121ca2643487f5975e/contract.json' with { type: 'json' };
import { Migration, MigrationCLI, col } from '@prisma/orm-postgres/migration';

export default class M extends Migration<Start, End> {
  override readonly startContractJson = startContract;
  override readonly endContractJson = endContract;

  override get operations() {
    return [
      this.dropColumn({ schema: 'public', table: 'venue', column: 'website' }),
      this.addColumn({
        schema: 'public',
        table: 'menu_item',
        column: col('category', 'text', { codecRef: { codecId: 'pg/text@1' } }),
      }),
    ];
  }
}

MigrationCLI.run(import.meta.url, M);
