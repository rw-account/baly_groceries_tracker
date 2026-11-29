# Location and depletion tracking

## Usage

- Add or edit an item and enter a location, numeric stock quantity, and daily usage (in the same unit). The stock date is the date on which the entered quantity was measured. The existing quantity-description field remains available for units or packaging details.
- Home groups items by trimmed, case-insensitive location. Location groups start collapsed; expand a group to view its items. Search stays a flat list for direct access. Existing unnamed locations are grouped under Unassigned location.
- With a positive known daily usage, the forecast is `ceil(quantity / dailyUsage)` calendar days from the stock date. Zero stock is depleted on the stock date. Estimated current stock is clamped at zero. Existing status, expiry and notification logic uses this same forecast.
- If daily usage is unknown, leave it blank and enter a manual expected-days estimate. Existing items without numeric quantity continue to use their original forecast and days-based stock actions until a numeric quantity is added.
- For a numeric refill, enter the measured quantity remaining before the refill (optional) and the total measured quantity after the refill (not just the added amount). If the previous measurement is available and the elapsed calendar days and observed consumption are positive, the rate is `(previous quantity - measured remaining quantity) / elapsed days`. The new total and inferred rate form the new forecast. Otherwise the entered positive rate, if any, is retained; if no rate is available, a manual forecast is requested. Stock corrections record the measured quantity without inferring a rate.

Example: 12 units were recorded five days ago. Today 2 remain, and the refill brings total stock to 16. The observed consumption is (12 - 2) / 5 = 2 units/day, giving an 8-day forecast from today.

## Assumptions and limitations

- Rates are constant between observations; the latest valid interval replaces the previous rate rather than averaging many intervals. A zero measured remainder may underestimate the in-stock consumption rate if stock ran out earlier than the refill. A missing measurement is never treated as zero. Equal or increasing measured stock and same-day/backdated intervals do not generate a positive rate.
- The app retains whole-calendar-day forecasts, the existing name uniqueness rule, existing notification thresholds, and English/Arabic locales. Locations are free-text labels, not separately managed entities. Quantities must use consistent units. Positive forecasts longer than 365,000 days are rejected as unreasonable input.
- Database version 3 adds nullable REAL quantity and dailyUsage columns and a location TEXT column. Existing rows and older history JSON are supported without fabricating a quantity or rate. Backup/restore continues to use the database file and existing upgrade path. Back up your inventory before installing a development build.

## Local verification

Run in the existing repository (Flutter version specified by `.fvmrc`):

```sh
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```

The included tests cover numerical forecasts, partial refills, invalid intervals, legacy map compatibility, serialization, and expandable home locations. The migration SQL was checked against Python SQLite using an actual copy of the previous schema. Flutter itself was not available in the implementation environment, so analyzer, Flutter tests, and an Android build still need to be run.
