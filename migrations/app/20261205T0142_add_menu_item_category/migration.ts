#!/usr/bin/env -S node
import type { Contract as Start } from '../../snapshots/022063f01169158d46f52dc9bdedef14a0a953b7c8f707277fab19fbf4418e73/contract';
import startContract from '../../snapshots/022063f01169158d46f52dc9bdedef14a0a953b7c8f707277fab19fbf4418e73/contract.json' with { type: 'json' };
import type { Contract as End } from '../../snapshots/da9e3586cba3a08a66c6a54aa8e1344ae092f77c408261fe2fcb7c53dd6ed698/contract';
import endContract from '../../snapshots/da9e3586cba3a08a66c6a54aa8e1344ae092f77c408261fe2fcb7c53dd6ed698/contract.json' with { type: 'json' };
import { Migration, MigrationCLI, col } from '@prisma/orm-postgres/migration';

export default class M extends Migration<Start, End> {
  override readonly startContractJson = startContract;
  override readonly endContractJson = endContract;

  override get operations() {
    return [
      this.addColumn({
        schema: 'public',
        table: 'menu_item',
        column: col('category', 'text', { codecRef: { codecId: 'pg/text@1' } }),
      }),
    ];
  }
}

MigrationCLI.run(import.meta.url, M);
