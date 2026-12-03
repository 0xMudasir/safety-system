import { configDefaults, defineConfig } from 'vitest/config';

const DATABASE_TESTS = 'tests/**/*.db.test.ts';

export default defineConfig({
  test: {
    projects: [
      {
        test: {
          name: 'unit',
          environment: 'node',
          include: ['tests/**/*.test.ts'],
          exclude: [...configDefaults.exclude, DATABASE_TESTS],
        },
      },
      {
        // Repository and schema tests against a real PostgreSQL 18 (DECISIONS A2.7).
        // The files share one test database, so they run one after another.
        test: {
          name: 'database',
          environment: 'node',
          include: [DATABASE_TESTS],
          globalSetup: ['tests/support/database/global-setup.ts'],
          fileParallelism: false,
        },
      },
    ],
  },
});
