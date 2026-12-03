import type { QueryConfig, QueryResult } from 'pg';
import type { z } from 'zod';
import type { SqlQuery } from './sql.ts';

/**
 * What every repository builds on: running parameterized queries (SED-8). The same
 * interface works on the whole database or inside one transaction, so a service can
 * group several repository writes in a single transaction (SRS 4.4 Consistency).
 *
 * Returned rows are parsed with a zod schema, so a mismatch between the SQL and the code
 * fails loudly instead of passing bad data on.
 */
export interface QueryRunner {
  /** Every returned row, each parsed with `rowSchema`. */
  many<RowSchema extends z.ZodType>(
    query: SqlQuery,
    rowSchema: RowSchema,
  ): Promise<z.output<RowSchema>[]>;

  /** The returned row, or undefined if there is none. More than one row is a bug and throws. */
  one<RowSchema extends z.ZodType>(
    query: SqlQuery,
    rowSchema: RowSchema,
  ): Promise<z.output<RowSchema> | undefined>;

  /** Runs a statement that returns no rows, and returns how many rows it changed. */
  execute(query: SqlQuery): Promise<number>;
}

/** The query method that a pg Pool and a pg PoolClient both have. */
interface PgQueryable {
  query(config: QueryConfig): Promise<QueryResult>;
}

/** QueryRunner on top of a pg Pool (whole database) or a pg PoolClient (one transaction). */
export class PgQueryRunner implements QueryRunner {
  private readonly queryable: PgQueryable;

  constructor(queryable: PgQueryable) {
    this.queryable = queryable;
  }

  async many<RowSchema extends z.ZodType>(
    query: SqlQuery,
    rowSchema: RowSchema,
  ): Promise<z.output<RowSchema>[]> {
    const { rows } = await this.run(query);
    return rows.map((row: unknown) => rowSchema.parse(row));
  }

  async one<RowSchema extends z.ZodType>(
    query: SqlQuery,
    rowSchema: RowSchema,
  ): Promise<z.output<RowSchema> | undefined> {
    const rows = await this.many(query, rowSchema);
    if (rows.length > 1) {
      throw new Error(`Expected at most one row, received ${String(rows.length)}`);
    }
    return rows[0];
  }

  async execute(query: SqlQuery): Promise<number> {
    const { rowCount } = await this.run(query);
    return rowCount ?? 0;
  }

  private run(query: SqlQuery): Promise<QueryResult> {
    return this.queryable.query({ text: query.text, values: [...query.values] });
  }
}

/**
 * The row of a statement that always returns one (INSERT or UPDATE … RETURNING on a row
 * that exists). No row means a bug, so it throws instead of passing undefined on.
 */
export function requireRow<Row>(row: Row | undefined, statement: string): Row {
  if (row === undefined) {
    throw new Error(`${statement} returned no row`);
  }
  return row;
}
