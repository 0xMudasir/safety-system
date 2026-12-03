/**
 * A parameterized SQL statement: the SQL text with numbered placeholders ($1, $2, ...)
 * and, separately, the values for them. PostgreSQL receives the values as parameters,
 * never as part of the SQL text, so a value can't change the statement (SED-8).
 *
 * Create one only with the `sql` template tag.
 */
export class SqlQuery {
  readonly text: string;
  readonly values: readonly unknown[];

  private constructor(text: string, values: readonly unknown[]) {
    this.text = text;
    this.values = values;
  }

  static fromTemplate(strings: TemplateStringsArray, values: readonly unknown[]): SqlQuery {
    const text = strings.reduce(
      (sqlText, nextPart, index) => `${sqlText}$${String(index)}${nextPart}`,
    );
    return new SqlQuery(text, values);
  }
}

/**
 * Template tag for SQL. Every `${value}` becomes a numbered parameter:
 * sql`SELECT * FROM users WHERE id = ${userId}` → text "... WHERE id = $1", values [userId].
 */
export function sql(strings: TemplateStringsArray, ...values: unknown[]): SqlQuery {
  return SqlQuery.fromTemplate(strings, values);
}
