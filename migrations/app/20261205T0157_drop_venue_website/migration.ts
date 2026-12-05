#!/usr/bin/env -S node
import type { Contract as End } from '../../snapshots/9bd21bea6ee194675286ec94f0abd7cc47c8eced3fae40121ca2643487f5975e/contract';
import endContract from '../../snapshots/9bd21bea6ee194675286ec94f0abd7cc47c8eced3fae40121ca2643487f5975e/contract.json' with { type: 'json' };
import type { Contract as Start } from '../../snapshots/da9e3586cba3a08a66c6a54aa8e1344ae092f77c408261fe2fcb7c53dd6ed698/contract';
import startContract from '../../snapshots/da9e3586cba3a08a66c6a54aa8e1344ae092f77c408261fe2fcb7c53dd6ed698/contract.json' with { type: 'json' };
import { Migration, MigrationCLI } from '@prisma/orm-postgres/migration';

export default class M extends Migration<Start, End> {
  override readonly startContractJson = startContract;
  override readonly endContractJson = endContract;

  override get operations() {
    return [this.dropColumn({ schema: 'public', table: 'venue', column: 'website' })];
  }
}

MigrationCLI.run(import.meta.url, M);
