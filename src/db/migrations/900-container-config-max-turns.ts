import type { Migration } from './index.js';

/**
 * `max_turns` on `container_configs`: caps the number of agentic turns the
 * provider runs per query. NULL falls back to the code default (20). Local
 * customization preserved across the file→DB container-config refactor —
 * before that refactor maxTurns lived in `groups/<folder>/container.json`,
 * which is now regenerated from the DB on every spawn.
 *
 * Local (fork) migration. Originally shipped as 019; renumbered to 026 when
 * upstream 2.4.0 introduced its own 019–025, then to 900 (clear of upstream's
 * range) when 2026.11.0 took 026. The `name` is the applied
 * identity recorded in schema_version and must never change.
 */
export const migrationMaxTurns: Migration = {
  version: 900,
  name: 'container-config-max-turns',
  async up(db) {
    await db.exec(`ALTER TABLE container_configs ADD COLUMN max_turns INTEGER;`);
  },
};
