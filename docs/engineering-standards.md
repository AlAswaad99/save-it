# Save It engineering conventions

## Flutter

Organize by feature, then by responsibility. Add folders only for code that needs them.

- Domain owns values, immutable models and repository contracts. Keep Flutter, Riverpod, persistence and concrete clients out. Prefer Freezed for multi-field state with equality and copy operations. Use explicit decoders where the wire format requires normalization.
- Data implements repositories for domain queries, stores for persistence, gateways for external operations and sources for device APIs. Use callRpc for database functions. Keep adapter providers beside their implementations.
- Application owns Riverpod controllers, derived queries and workflow coordination. Use Notifier for synchronous state, AsyncNotifier for asynchronous state, FutureProvider for reads and StreamProvider for events. Use explicit provider declarations in features. Keep generated providers in core infrastructure. Dispose parameterized reads when no longer observed.
- Presentation renders state, handles navigation and dialogs, and owns ephemeral UI state. Watch state to render and read notifier methods for commands. Keep operation flags in observable state. Avoid direct backend calls.
- Use snake_case files and suffixes matching responsibilities. Put only shared infrastructure in core. Put test doubles in test/fakes unless required by runtime paths.
- Make changes incrementally. Add regression tests for loading, success and failure where applicable. Run Flutter analysis and tests. Regenerate localization and model files from their sources.

## Admin and database

Keep route parsing, shared validation, data access and UI components separate. Prefer URL parameters for filters, server data for shared records and React state for temporary interactions. Run lint, type checking, tests and a production build.

Keep stock and order transitions in PostgreSQL functions. Use forward migrations and pgTAP on an isolated stack. Test Edge Functions with Deno. Keep hosted deployments separate from checks.

## Local verification

Run these commands from `app/` with the Flutter version pinned in CI.

```sh
flutter pub get
dart run build_runner build
dart tool/check_architecture.dart
flutter analyze
flutter test --coverage
dart tool/check_coverage.dart
```

Use `test/unit/` for pure logic and `test/widget/` for screens and multi-screen flows. Use Riverpod overrides with `test/fakes/`. The formatter check in CI excludes generated files. The architecture check examines direct feature imports and exports and flags controllers in data and named test doubles in production features.

From `admin/` run `pnpm install --frozen-lockfile`, `pnpm lint`, `pnpm typecheck`, `pnpm test` and `pnpm build`. Run `deno test --allow-env supabase/functions` from the project root.
