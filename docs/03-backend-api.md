# 03. Backend API

The apps talk to Supabase in three ways:
1. **RPCs:** Postgres functions, called with `supabase.rpc(...)`.
2. **Direct table access:** limited by RLS; used for simple reads and writes of a user's own data.
3. **Edge Functions:** used for anything that needs secrets, the Auth admin API, or produces files.

## 1. Error codes

RPCs raise errors with `raise exception using errcode = 'P0001', message = 'SIxxx', detail = <json>`. The app maps each `SIxxx` code to a message in `app/lib/core/errors/error_messages.dart`. The admin web does the same in `admin/lib/errors.ts`.

| Code | Meaning | Detail |
|---|---|---|
| SI001 | Not allowed for this role | — |
| SI002 | Customer suspended | `{support_email}` |
| SI003 | Too many active orders | `{max}` |
| SI004 | Quantity over the per-listing limit | `{listing_id, max}` |
| SI005 | Not enough stock | `{listing_id, available}` |
| SI006 | Listing not available (removed, not today, window ended, restaurant closed) | `{listing_id}` |
| SI007 | Basket has items from more than one restaurant | — |
| SI010 | Pickup window outside opening hours or the allowed pickup times | `{opens, closes, earliest, latest}` |
| SI011 | Pickup window must be today | — |
| SI012 | Window change conflicts with existing orders | — |
| SI013 | Restaurant suspended: listing actions not allowed | `{support_email}` |
| SI020 | Discount below the minimum | `{min_discount}` |
| SI021 | Quantity lower than the amount already reserved | `{reserved}` |
| SI030 | Code not found for this restaurant | — |
| SI031 | Order already collected | `{collected_at}` |
| SI032 | Order expired | — |
| SI033 | Order cancelled | `{reason}` |
| SI034 | Pickup window not started yet | `{starts_at}` |
| SI035 | Too many wrong pickup codes | `{retry_after_seconds}` |
| SI040 | Cancel reason required | — |
| SI041 | Order can't be cancelled in its current status | `{status}` |
| SI050 | Too many login codes requested | `{retry_after_min}` |
| SI051 | Profile not completed (name, phone or terms missing) | — |
| SI060 | Account can't be deleted while a Reserved order exists | `{order_id}` |
| SI070 | Admin cannot reset or deactivate their own account | — |

## 2. Public RPCs (guest and customer)

| Function | Arguments | Returns | Req |
|---|---|---|---|
| `nearby_restaurants` | `lat, lng, radius_m default setting, category_id null, tag_ids smallint[] null, q text null` | Rows of `{id, name, logo_url, distance_m, window_start, window_end, min_price, items_left}`. Only active restaurants that are open now and have at least one visible listing. Ordered by distance. | CA-06, CA-07 |
| `restaurant_detail` | `restaurant_id` | Restaurant info, today's opening hours, today's window, lat/lng (for Directions) | CA-08 |
| `restaurant_listings` | `restaurant_id` | Visible listings: id, name, category, tags, prices, `quantity - quantity_reserved`, photo_url, plus the `max_units_per_listing` setting | CA-08, CA-09 |
| `public_settings` | — | `{currency, max_units_per_listing, max_active_orders, support_email, prices_include_vat, search_radius_m}` | — |

`restaurant_detail` returns `address`, `area_name`, `phone`, today's `opens_at` and `closes_at` (`HH:MM` in Asia/Dubai), `is_closed`, `window_start`, `window_end`, and `lat`/`lng`. `restaurant_listings` returns `{max_units_per_listing, listings}`. Each listing has `category`, `tags`, `original_price`, `discounted_price`, `available` (`quantity - quantity_reserved`) and `photo_url`. `logo_url` and `photo_url` are object paths in the public buckets. A missing restaurant returns null from `restaurant_detail`.

`nearby_restaurants` reads `search_radius_m` when `radius_m` is omitted. `category_id` keeps listings in that one category. `tag_ids` matches a listing that has any of those tags. The `Contains nuts` id is the exception: passing it hides listings with that tag, which is the "No nuts" chip. `q` is a case-insensitive substring of the restaurant name. Filters apply together. `min_price` and `items_left` count only the listings that match. `logo_url` is the object path in the public `restaurant-logos` bucket. The app builds the public URL.

## 3. Customer RPCs

| Function | Arguments | Returns | Req |
|---|---|---|---|
| `complete_profile` | `full_name, phone, accept_terms boolean` | Fills the profile for a new customer (C-13) and queues the `welcome` email. Fails with SI051 unless `accept_terms` is true and the name and E.164 phone are present. A later call updates the name and phone and does not queue the email again. | CA-03 |
| `reserve_order` | `restaurant_id, items jsonb [{listing_id, quantity}]` | `{order_id, code, pickup_token, total, window_start, window_end}`. All or nothing. `pickup_token` is 32 hex characters and is returned only here. Errors SI051, SI002–SI007. Authenticated customers only. | CA-11, SR-06, SR-07 |
| `my_orders` | `scope text ('active'\|'past')` | The caller's orders, newest `reserved_at` first. Each row is `{id, code, status, restaurant_name, address, lat, lng, window_start, window_end, total, cancel_reason, cancel_note, reserved_at, items[{name, quantity, line_total}]}`. `active` is `reserved`. `past` is `collected`, `cancelled`, and `expired`. Any other scope is SI001. Authenticated customers only. | CA-14 |
| `my_status` | — | `{status, noshow_count, warn_at, suspend_at}`. `status` is the profile status. `noshow_count` is expired orders after `suspension_lifted_at` and inside `noshow_suspend_period_days`. `warn_at` and `suspend_at` are the counts from `app_settings` (`noshow_warn_count`, `noshow_suspend_count`). Authenticated customers only. SI001 otherwise. | CA-17, SR-04 |

**`reserve_order`** does the following in one transaction:
1. Checks that the caller is a customer, that their profile is complete (SI051) and that their status is not `suspended`.
2. Checks that their active `reserved` orders number fewer than `max_active_orders`.
3. Locks the listings with `SELECT … FOR UPDATE ORDER BY id`. The fixed order prevents deadlocks.
4. For each item, checks that the listing belongs to `restaurant_id` and is visible, and that `quantity` is at most `max_units_per_listing` and at most what's available.
5. Inserts the order and its items, copying in the prices and `commission_rate`.
6. Increases `quantity_reserved`.
7. Queues push `order_confirmed` and email `order_confirmation` to the customer, and push `new_order` to the restaurant user. Those are the template names in `06-notifications.md`.

An incomplete profile (name, phone, or terms missing) is SI051, before the suspension check. SI002's detail is `{support_email}` from `app_settings`. SI003's detail is `{max}`. SI004 is `{listing_id, max}`, SI005 is `{listing_id, available}`, and SI006 is `{listing_id}`. A listing that belongs to another restaurant is SI007. Duplicate `listing_id` values in `items` are added together before those checks. `customer_name` is the first word of the profile name. `total` is the sum of the discounted line totals. `commission_amount` is `round(total * commission_rate, 2)`. The code comes from `generate_order_code` and is retried when it collides. The same insert stores only the SHA-256 of a 16-byte `pickup_token`. The confirmation email carries the six-character code and not the token. A failed check reserves nothing and queues nothing.

## 4. Restaurant RPCs

| Function | Arguments | Returns | Req |
|---|---|---|---|
| `accept_restaurant_terms` | — | Sets `restaurants.terms_accepted_at` for the caller. SI001 unless the caller is a restaurant with a row. A later call keeps the first time. | BM-01 |
| `set_pickup_window` | `starts_at time, ends_at time` | the window. Errors SI010–SI012 | BM-02, SR-02 |
| `pickup_window_context` | — | `{date, opens, closes, is_closed, earliest, latest, starts_at, ends_at}` for the window screen. Times are `HH:MM` in Asia/Dubai. `earliest` and `latest` come from `app_settings`. SI001 unless the caller is a restaurant. | BM-02 |
| `listing_rules` | — | `{min_discount, date}`. `min_discount` comes from `app_settings`. `date` is `app_today()`. SI001 unless the caller is a restaurant. | SR-01 |
| `my_listings` | — | Today's listings for the caller, excluding `removed`. Each row includes `badge`: `draft`, `live` (`listing_is_visible`), `sold_out` (nothing left, even if the listing would otherwise be hidden), or `hidden`. | BM-05, BM-06 |
| `today_summary` | — | `{status, support_email, cancellation_warning, date, window, live_listings, items_left, reserved, collected}`. `support_email` comes from `app_settings`. `cancellation_warning` is true when the restaurant is active and its cancellation count is at the warn threshold and below the pause threshold (BR-20). `date` is `app_today()`. `window` is null until one is set. Live counts are today's `live` listings only. Reserved and collected count today's window, not earlier days. | B-03 |
| `copy_yesterday_listings` | — | Copies yesterday's `live` listings into today as drafts (`name`, category, prices, quantity, photo, tags, `copied_from_id`; `quantity_reserved` 0). Returns today's draft copies. A row already copied today, including one later published or removed, is skipped. SI013 while suspended. | BM-04 |
| `publish_listings` | `listing_ids uuid[]` | Sets them to `live`. Requires today's window to be set. SI013 while suspended. | BM-03, BM-04, BM-12 |
| `restaurant_orders` | `status order_status null` | Today's orders for the caller's restaurant, newest `reserved_at` first. Each row is `{id, code, status, customer_name, reserved_at, window_start, window_end, total, cancel_reason, cancel_note, items[{name, quantity, line_total}]}`. `customer_name` is the first-name snapshot. A null status returns every status. Another day, and another restaurant, are left out. SI001 unless the caller is a restaurant. | BM-08 |
| `confirm_pickup` | `code text` | `{order_id, customer_name, items, total}` on success. `code` is the six-character code, with spaces ignored, or `saveit:v1:` plus the 32-hex token. An unknown code and another restaurant's code both return `{error: SI030}`. After `pickup_fail_limit` misses the next call returns `{error: SI035, detail: {retry_after_seconds}}` until `pickup_lock_seconds` have passed. Those two are returned, not raised, so the pause is kept. SI031–SI034 are still raised (SI034 = Too early). A success clears the miss count. Works while the restaurant is suspended. | BM-09, BM-12 |
| `cancel_order` | `order_id, reason, note null` | `{order_id, status, stock_returned}`. Restaurants and admins. Returns stock when `app_now()` is still before the window end, then queues `order_cancelled` (push and email). A paused restaurant can still cancel a reserved order. The call then applies BR-20. SI040 when the reason is missing, not one of the four values, `other` has no note, or a restaurant sends `customer_request`. SI041 `{status}` when the order is not reserved. SI001 for another role or another restaurant's order. | BM-10, SR-05, AD-04, BR-20 |
| `payout_summary` | `month date` | `{restaurant_id, restaurant, month, orders, sales, commission, due, rows}`. Pass any date in the month. `month` returns as YYYY-MM. Money is returned as two-decimal AED strings. Each row has `code`, `collected_at` (Dubai local YYYY-MM-DD HH:MM:SS) and `total`, ordered by collection time then code. Collected orders only, by `collected_at` in Asia/Dubai. `sales` is the sum of totals. `commission` is `round(sum(total * commission_rate), 2)` once for the month. `due` is sales minus commission. Restaurants see only their own report. Active admins must pass `restaurant_id`. Empty months return zero totals and an empty array. | BM-11, BR-21 |

**`set_pickup_window`** writes one window for `app_today()` in Asia/Dubai. The arguments are times on that day. SI011 when the end is not later than the start, because the window would leave today. SI010 when the restaurant is closed today, or the window is outside today's opening hours or outside `pickup_earliest` and `pickup_latest`. When closing is after midnight, the window still has to end on today, so the latest bound is `pickup_latest`. The detail is `{opens, closes, earliest, latest}`. When orders already use today's window, the end can only move later, and the start can change only before the window has started (SI012). With no orders, both times can change. A second call on the same day updates that row.

Listings are created and edited directly on the `listings` table under RLS. A trigger checks every insert and update: the date must be `app_today()` (`listing_date`), the discount must meet `min_discount` (SI020), and `quantity` cannot fall below `quantity_reserved` (SI021). Setting `status` to `live` also requires today's pickup window (`window_not_set`). While the restaurant is suspended, a restaurant insert or update on `listings`, and an insert, update, or delete on `listing_tags`, raises SI013. Orders stay readable. `publish_listings`, `remove_listing`, and `copy_yesterday_listings` also raise SI013.

`publish_listings` sets today's drafts to `live`. It raises `window_not_set` when today's window is missing, SI001 when an id is not one of the caller's drafts or live listings for today, and SI013 while the restaurant is suspended. `remove_listing` sets `status` to `removed`. Order rows and their items stay.

`cancel_order` locks the order, and the listings in id order when it returns stock. `stock_returned` is true only when `app_now()` is before `ends_at`. That update changes `quantity_reserved` and nothing else, so it is allowed while the restaurant is paused. Any other listing change still raises SI013. The push payload is `{restaurant, reason, order_id, route}` with `route` `/orders/{id}`. The email payload is `{restaurant, reason, note, items, order_id, explore_route}`. `items` is `[{name, quantity, line_total}]` and `explore_route` is `/explore`. The apology line lives in the email template. BR-20 then counts cancellations after `cancellation_lifted_at` and inside `restaurant_cancel_period_days`. An expiry is not a cancellation. At `restaurant_cancel_suspend_count` the restaurant becomes `suspended`. The warning is not stored: `today_summary.cancellation_warning` is true only while the restaurant is active and the count is at the warn threshold and below the pause threshold. `admin_set_restaurant_status` to `active` sets `cancellation_lifted_at` to `app_now()` and writes `audit_log`.

## 5. Admin RPCs

| Function | Arguments | Req |
|---|---|---|
| `admin_set_customer_status` | `user_id, action ('suspend'\|'lift')` | AD-04, SR-04. `suspend` sets the customer `suspended`. `lift` sets `active` and `suspension_lifted_at` to `app_now()`. SI001 unless the caller is an admin and the user is a customer. |
| `admin_set_restaurant_status` | `restaurant_id, status` | AD-02. Setting `active` also sets `cancellation_lifted_at` (BR-20) |
| `admin_edit_restaurant` | `target, form` | AD-02. Active admins can update the restaurant, contact profile and all seven opening hours together. Omit place or logo_path to keep the existing value. Ownership, email and status stay unchanged. |
| `admin_register_admin` | `target_id, full_name` | AD-01. Promotes an auth user whose `app_metadata.role` is `admin`, and writes `create_admin`. SI001 for yourself, a blank name, or anyone else |
| `admin_deactivate_admin` | `target_id` | AD-01. Sets `profiles.is_active` false for another admin and writes `deactivate_admin`. SI070 for yourself. The edge function also bans the auth user |
| `admin_note_password_reset` | `target_id` | AD-01. Writes `reset_admin_password` for another active admin. SI070 for yourself |
| `admin_search_orders` | `q, date_from, date_to, restaurant_id, status, page` | AD-04. Returns `{page, page_size, total, rows}`. Each row is `{id, code, reserved_at, restaurant_id, restaurant_name, customer_name, item_count, total, commission_amount, status}`. `page_size` is 25. Dates are the Asia/Dubai day of `reserved_at`. `customer_name` is the profile name when the customer still exists. Search matches the code, that name, the name stored on the order, the email, and the phone. `status` is an order status or null for all. SI001 unless the caller is an admin, the status is unknown, or `date_from` is after `date_to` |
| `admin_search_customers` | `q, status, page` | AD-04. Returns `{page, page_size, total, rows}`. Each row is `{id, full_name, email, phone, status, order_count, noshow_count}`. `page_size` is 25. `status` is `active`, `warned`, `suspended`, or null for all. `noshow_count` is expired orders after `suspension_lifted_at` and inside `noshow_suspend_period_days`. A lift sets that timestamp, so earlier no-shows drop out of the count. Search matches name, email, or phone. SI001 unless the caller is an admin, or `status` is not one of those values |
| `admin_export_orders` | `date_from, date_to, restaurant_id null` → rows for CSV | AD-05. One row per order whose Dubai `reserved_at` falls in the range. Each row is `{code, date, restaurant, items, quantities, total, status}`. `items` and `quantities` are joined in name order with `"; "`. `date` is `YYYY-MM-DD`. `total` has two decimal places. Commission is not included. A null `restaurant_id` is every restaurant. SI001 unless the caller is an admin, a date is missing, or `date_from` is after `date_to` |

Every admin RPC starts with `if not is_admin() then raise 'SI001'` and writes to `audit_log`.

`expire_orders` runs from pg_cron every 5 minutes and is not granted to the API. It sets `reserved` orders whose window `ends_at` is before `app_now()` to `expired`, leaves `quantity_reserved` unchanged, queues push `order_expired` for each order that still has a customer, then calls `refresh_customer_status` for each of those customers. A second run does not queue the same order again. `refresh_customer_status(customer)` counts expired orders after `suspension_lifted_at`. At `noshow_warn_count` inside `noshow_warn_period_days` the status becomes `warned`. At `noshow_suspend_count` inside `noshow_suspend_period_days` it becomes `suspended`. The warning clears when the 7-day count drops. A suspension stays until `admin_set_customer_status` lifts it (BR-10).

`send_reminders` runs from pg_cron every 5 minutes and is not granted to the API. For each `reserved` order with a customer, no `reminder_sent_at`, and a window end inside `reminder_minutes` and still in the future, it queues push `pickup_reminder` (`{restaurant, end, order_id, route}`, route `/orders/{id}`) and sets `reminder_sent_at`. A second run does not queue that order again. The welcome email is queued by `complete_profile` the first time a customer accepts the terms.

## 6. Edge Functions

| Function | Called by | Purpose | Req |
|---|---|---|---|
| `auth-send-email` | Supabase Auth (Send Email Hook) | Sends the login-code email through Resend. Enforces 3 codes per email per hour (SI050). Verifies the hook signature. A limit or failure is returned as HTTP 200 with `{error: {http_code, message}}`, which is the only shape Auth will pass on to the app. | CA-04, BM-01 |
| `dispatch` | pg_cron through pg_net | Drains `outbox`: FCM HTTP v1 for push (removes tokens FCM marks `UNREGISTERED`), Resend for email with the outbox id as the idempotency key. `claim_outbox` leases a row so a second run does not send it again. A failure stays `pending` and retries after 1, 5, 15, then 60 minutes, up to 5 attempts, then `failed`. The function checks `DISPATCH_SECRET` (`x-dispatch-secret`). The cron reads vault secrets `dispatch_url` and `dispatch_secret`. | CA-15, CA-16, BM-07 |
| `admin-create-restaurant` | Admin web | Accepts `{email, form}` from an active admin. Form contains name, phone, area_id, logo_path, the selected Places details and hours ordered Sunday through Saturday. Each day has is_closed, opens_at and closes_at. The Auth metadata trigger consumes the admin-supplied setup metadata, writes the Business profile, restaurant, hours and audit entry in the same transaction, then removes the setup metadata. Duplicate logins return HTTP 409. Deploy the migration before the function. | AD-02 |
| `admin-create-admin` | Admin web | `{action: "create", full_name, email, password}` creates the auth user (`app_metadata.role = admin`, password at least 12 characters) and calls `admin_register_admin`. `{action: "deactivate", user_id}` calls `admin_deactivate_admin` and bans the auth user. SI070 for yourself. `email_in_use` when the email already exists | AD-01 |
| `admin-reset-password` | Admin web | `{user_id}` calls `admin_note_password_reset` and returns `{password}` once (SI070 for yourself). Admins change their own password through Supabase Auth after re-entering the current one (A-12, minimum 12 characters). | AD-01 |
| `delete-account` | Customer app | Calls `delete_own_account` with the caller's JWT. SI060 `{order_id}` while a Reserved order exists (the newest one). Otherwise sets `customer_name` to "Deleted customer" and `customer_id` null, then deletes the auth user. The profile and device tokens go with the user. Totals, commission, status and items stay. | CA-05, NF-11 |
| `payout-report` | App and admin | `?month=YYYY-MM&format=pdf\|csv[&restaurant_id=]`: authenticated GET using the caller’s bearer token. Returns a private, non-cacheable PDF attachment (pdf-lib) or UTF-8 CSV (BOM, CRLF) from `payout_summary`. A restaurant ID is required for admins. Invalid parameters return 400, missing authentication 401 and denied access 403. Names outside the PDF font’s character set use the restaurant ID on the page and the original name in PDF metadata and CSV | BM-11 |

All functions check the caller's JWT and role, except `auth-send-email` and `dispatch`, which check a shared secret or the hook signature.
