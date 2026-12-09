# S3PAPD UI/UX Redesign — Implementation Plan

> **For agentic workers:** Use `superpowers:executing-plans` (native, this session) or `superpowers:subagent-driven-development`. Steps use checkbox syntax.

**Goal:** Replace the default Bootstrap/Material UI with a token-driven, accessible, workflow-first design across Laravel Blade and Flutter Android.

**Architecture:** A shared visual system (emerald/amber/neutral, Plus Jakarta Sans, flat bordered panels, visible 6-step workflow) implemented twice: Blade components + one local CSS/JS bundle; Flutter theme + shared widgets. Backend gains only the API action surface needed by Android; all state changes go through the existing `StatusTransitionService`.

**Tech Stack:** Laravel 12, Blade, Bootstrap 5.3, DataTables, vanilla JS, Flutter 3.50, Provider, Dio, PHPUnit, Flutter test.

**Spec:** `docs/superpowers/specs/2026-12-10-ui-ux-redesign-design.md`

## Global Constraints

- Keep six statuses and RBAC unchanged; never bypass `StatusTransitionService`.
- All UI copy Indonesian; timezone WIB.
- Fonts and icons local; no runtime font fetch.
- Web touch targets ≥44px; Android ≥48dp; contrast ≥4.5:1.
- Dark mode web + Android, following system with manual override on web.
- No new JS framework, no new Flutter UI package.

## Review Focus

- A developer opens a request assigned to them but status `diajukan`: action buttons must not appear and API must reject the transition.
- An operator opens a request from another OPD: UI must show 403, not an empty detail.
- A 360px table row with a long title must not push the status/action off-screen.
- A 422 from the mobile action sheet must retain entered text and show the field error.
- Dark-mode muted text and status tints must remain legible, not just invert.

---

### Task 1: API action surface

**Files:**
- Create: `backend/app/Http/Controllers/Api/PermintaanAksiController.php`
- Create: `backend/app/Http/Requests/KerjakanPermintaanRequest.php`
- Modify: `backend/routes/api.php`
- Modify: `backend/app/Http/Resources/PermintaanDetailResource.php`
- Modify: `backend/app/Http/Controllers/Api/PermintaanController.php`
- Test: `backend/tests/Feature/ApiActionTest.php`

**Interfaces:**
- `GET /api/permintaan/{id}` returns `aksi.kerjakan|tambah_progres|selesai: bool`.
- `POST /api/permintaan/{permintaan}/kerjakan|progres|selesai` returns `{success, message, data: detail}`.
- Detail resource keys stay unchanged; only additive keys.

- [ ] Write `ApiActionTest` covering assigned developer full flow, other developer 403, operator 403, missing completion note 422, and permission flags.
- [ ] Run the new test; expect failures on 404 routes.
- [ ] Add controller/request/routes/resource flags; implement with policy + transition service.
- [ ] Run `php artisan test --filter=ApiActionTest`; expect green.
- [ ] Run full backend suite; expect green.
- [ ] Commit API surface.

### Task 2: Web foundation

**Files:**
- Create: `backend/public/assets/app.css`, `backend/public/assets/app.js`
- Create: `backend/resources/views/components/{icon,status-badge,priority-badge,avatar,empty-state}.blade.php`
- Rewrite: `backend/resources/views/layouts/app.blade.php`
- Modify: `backend/resources/views/auth/login.blade.php`

**Interfaces:**
- `x-icon name="..."` renders a 1.8-stroke SVG `aria-hidden`.
- `x-status-badge :status="$enum"` renders dot + label; `x-priority-badge :prioritas="$enum|null"`.
- Layout exposes `@yield('title')`, `@yield('content')`, `@stack('styles')`, `@stack('scripts')`.

- [ ] Add local variable font and CSS tokens for light/dark.
- [ ] Build skip link, sidebar, topbar, mobile bottom nav, theme toggle, toast, confirm dialog.
- [ ] Build login split layout with accessible fields and password toggle.
- [ ] Verify login at 360/1440, light/dark; keyboard tab order.

### Task 3: Web product pages

**Files:**
- Rewrite: `dashboard.blade.php`, `permintaan/index.blade.php`, `show.blade.php`, `create.blade.php`, `edit.blade.php`, `_form.blade.php`
- Rewrite admin index/form pages, `errors/403.blade.php`
- Modify: `DashboardController` only if needed for view data
- Modify: `PermintaanController@data` only if query filter needed by list deep link

- [ ] Dashboard: greeting, status rail, attention metric, latest requests, admin OPD/priority/workload panels.
- [ ] List: custom toolbar, DataTables without duplicate search, mobile card rows, query-string status preselection.
- [ ] Detail: sticky workflow rail, action panel, timeline, progress, attachments.
- [ ] Forms/admin: sectioned fields, sticky action bar, inline errors, confirm dialog.
- [ ] Verify 360/768/1440 no horizontal scroll; light/dark; XSS payload remains text.

### Task 4: Flutter theme and screens

**Files:**
- Create: `mobile/lib/theme/app_theme.dart`, `mobile/lib/widgets/brand_mark.dart`
- Modify: `mobile/lib/main.dart`, `mobile/lib/screens/screens.dart`, `screen_detail.dart`, `mobile/lib/widgets/widgets.dart`, `mobile/lib/widgets/format.dart`, `mobile/pubspec.yaml`

- [ ] Add Plus Jakarta Sans asset + text/color/spacing tokens; light and dark `ThemeData`.
- [ ] Rebuild login, list (search/filter/skeleton), detail (workflow rail), settings.
- [ ] Add action bottom sheets for developer start/progress/complete.
- [ ] Add provider/model/action tests; run `flutter test`.
- [ ] `flutter analyze` no error/warning; build APK; install on emulator; verify light/dark.

### Task 5: Verification and delivery

- [ ] Run backend suite, Flutter tests, analyze, release build.
- [ ] Playwright: login, dashboard, list, detail at 360/768/1440, light/dark; screenshots in `docs/screenshots/ui-*`.
- [ ] Update README/Postman/AI statement counts and feature notes.
- [ ] Commit backend, web, mobile, docs separately; tag `ui-ux-modern`; push.