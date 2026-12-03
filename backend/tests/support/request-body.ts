/** A copy of the request body with one field changed, or left out when the value is undefined. */
export function withField(body: object, field: string, value: unknown): object {
  const others = Object.fromEntries(Object.entries(body).filter(([key]) => key !== field));
  return value === undefined ? others : { ...others, [field]: value };
}
