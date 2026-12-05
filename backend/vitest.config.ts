import { configDefaults, defineConfig } from 'vitest/config';

const DATABASE_TESTS = 'tests/**/*.db.test.ts';

/** Checks every API answer in the tests against the API documentation (MNT-3). */
const SETUP_FILES = ['tests/support/openapi/check-documented-responses.ts'];

export default defineConfig({
  test: {
    // MNT-2: at least 70 % line coverage of the business logic, the module services.
    // `npm run test:coverage` fails below it; the HTML report is in coverage/.
    coverage: {
      provider: 'v8',
      include: ['src/**/*.ts'],
      reporter: ['text-summary', 'html'],
      thresholds: { 'src/modules/**/*.service.ts': { lines: 70 } },
    },
    projects: [
      {
        test: {
          name: 'unit',
          environment: 'node',
          include: ['tests/**/*.test.ts'],
          exclude: [...configDefaults.exclude, DATABASE_TESTS],
          setupFiles: SETUP_FILES,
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
          setupFiles: SETUP_FILES,
          fileParallelism: false,
        },
      },
    ],
  },
});
