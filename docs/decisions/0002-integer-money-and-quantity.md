# ADR 0002 — Integer money and quantities

- **Status:** Accepted (v0.5, D-024)
- **Date:** 2026-12-08

## Context

Binary floating point causes rounding errors in money and stock. Dart has no built-in decimal type and JSON numbers become doubles in Dart and JavaScript by default. Products are sold in pieces, cartons, kilograms and liters, so quantities may be fractional.

## Decision

- **Money** is an integer number of **santim** (1 ETB = 100 santim). Postgres `bigint`, Dart `int`, TypeScript `bigint`/`number` within safe range, JSON as an integer.
- **Quantity** is an integer number of **thousandths of the product's base unit** (`qty_milli`). 1.5 kg with base unit kg = `1500`. 2 cartons of 12 bottles with base unit bottle = `24000`.
- **Unit conversion factor** is an integer number of base units per unit, also in thousandths (`factor_milli`): carton = 12 bottles → `12000`. Line base quantity = `qty_milli * factor_milli / 1000`, which is exact when both are integers.
- **Line totals** = `unit_price_santim * qty_milli / 1000`, rounded **half-up to the nearest santim**, computed once at line creation and stored. Totals are sums of stored line amounts, never recomputed from current prices.
- JSON values stay within ±2^53 so they are safe in JS and Dart.
- Formatting to "ETB 1,234.50" and parsing user input happen only at the UI edge, through one shared helper per app.

## Consequences

- No float arithmetic in domain code on either side; lint/review checks enforce it.
- Fractions smaller than 0.001 of a base unit are not representable — acceptable for retail goods; revisit if needed.
- Every transaction line snapshots `factor_milli` and `unit_price_santim` (see ADR 0001 §8).
