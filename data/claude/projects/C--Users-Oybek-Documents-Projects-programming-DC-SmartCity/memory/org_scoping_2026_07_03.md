---
name: org_scoping_2026_07_03
description: "Org+role-based data scoping architecture decisions (Obodonlashtirish trigger) — District model, Employee reset, scope"
metadata: 
  node_type: memory
  type: project
  originSessionId: 651cdb8f-179e-4add-86a2-083223842700
---

User asked (2026-07-03) for a report on the Obodonlashtirish module and to implement proper
role-based + organization-based access control: each org employee should only see their own
org's data; an org's manager (`orgresponsible` role) gets full CRUD within their own org only;
critically, one organization "type" (e.g. "Obodonlashtirish boshqarmasi") must be able to exist
as multiple independent branches split by district (Asaka tumani, Andijon tumani, Marhamat
tumani, ...), and every organization should be able to register its own employees.

Three design decisions were confirmed via AskUserQuestion before implementation:

1. **Branch model:** flat — `Organization.District` (string) field, one `Organization` row per
   district branch (same `TypeId`, different `District`). NOT a parent/child hierarchy. User
   also asked for org creation to be two-step: pick Type first, then pick District — implemented
   in `OrganizationsPage.tsx`.
2. **Existing Employee data:** the old `Employee` table (no `OrgId`, just free-text `Department`)
   was **wiped** during the migration (`DELETE FROM employees` in
   `20260703072629_AddEmployeeOrgId.cs`) rather than heuristically mapped. Organizations will
   re-enter their own employees once org-scoped CRUD is live.
3. **Scope of rollout:** apply org-scoping broadly, not just to Employees — done for Employees,
   MedCheckup (Farovon hayot), and Obodonlashtirish/Cemetery in round 1. In round 2 (same day,
   2026-07-03) the user asked to finish the remaining parts and also wipe Obodonlashtirish data
   the same way Employees was wiped, requiring re-entry via manual CRUD or Excel import (with
   templates). This was completed: `Cemetery`/`ObodonProject`/`ProtectedTree`/`Vehicle` all got a
   real `OrgId` FK (replacing the old `Cemetery.District`-string workaround), their tables were
   wiped in the same migration, and the Excel import pipeline (`ImportEndpoints.cs`,
   `IImportModule`, all 5 modules including a new `EmployeeImportModule`) was threaded with
   `orgId` end-to-end. Frontend `ObodonlashtirishPage.tsx`'s 4 tabs (Qabristonlar/Loyihalar/
   Daraxtlar/Transport) all got matching org-scoping UI (org filter, Tashkilot column, Org select
   in modals, orgId-bound import). A static code-review audit of every org-scoped endpoint found
   no gaps.

Full architecture, the reusable `CanAccessOrg()` pattern, and the "how to add scoping to a new
module" recipe live in `DOCs/ARXITEKTURA_Org_Scoping.md` — read that file first before touching
any org-linked endpoint. See also [[architecture]].

**Round 3 (2026-07-04) — Murojaat module + Mening hududim map:** User asked to start on the
"Murojaat" and "Mening hududim" (My District) tasks from `DOCs/REJA_2026-06-27_Implementation_Plan.md`.
Findings and decisions:
- Murojaat's core Task 1.1 (MFY/org select, deadline, TG peer-to-peer, Excel export) was already
  fully implemented from an earlier session — only true gap was org-scoping (Murojaat had none).
  User confirmed: add org-scoping (`MurojaatEndpoints.cs`, same `ResolveScope`/`CanAccessOrg`
  pattern) AND let citizens pick the relevant organization when filing a complaint via the
  Telegram bot (`TelegramBotService.cs`), routing peer-to-peer TG messages straight to that org.
  Implemented as a 2-step conversation (org name → branch/district, mirroring the OrganizationsPage
  Type→District UX), scoped to `OrganizationType.Id == 3` ("Davlat tashkiloti") only.
  Also loosened `GET /murojaatlar/mfylar` from `OperatorUp` to `AllAuthenticated` since
  "Mening hududim" (accessible to any role with the "services" module) needed to call it.
- Mening hududim's bordered-map task was blocked on real GeoJSON boundary data, which didn't
  exist in the repo. User approved: fetch Andijon viloyati district boundaries automatically from
  OSM (Overpass for relation IDs, Nominatim `/lookup?polygon_geojson=1` for geometry) as a
  **provisional** data source, to be replaced later with an official GIS file or a better method.
  Result: 15 of 16 canonical districts (from the `Mfy.District` seed) got real polygons, saved to
  `frontend/public/geo/andijon-tumanlar.geojson`. Only "Qo'shtepa tumani" (a district created in
  Uzbekistan's ~2022 administrative reorganization) has no OSM polygon yet — falls back to a point
  marker. "Boz tumani" matched OSM's still-unrenamed "Bo'ston tumani" polygon. MFY (mahalla)-level
  boundaries are not mapped in OSM at all and were out of reach — only a real MFY list (from
  `/murojaatlar/mfylar`) is shown per selected district, no MFY polygons.
- Deliberately did NOT touch `ModuleMap.tsx` (the shared Yandex-Maps-based map component used by
  other pages) to add polygon support — kept `MyDistrictPage.tsx`'s existing standalone Leaflet
  usage instead, to avoid any risk to Obodonlashtirish/TozaHudud/UylarNazorat/IssiqlikNazorat pages.

**Round 4 (2026-07-07) — legacy seeder crash + per-org Employees UX:** User manually tested employee
entry post-wipe and hit a startup crash: `DbUpdateException`/FK violation on
`fk_employees_organizations_org_id`. Root cause: `Features/ObodonDataSeeder/ObodonDataSeeder.cs`
was a leftover `IHostedService` from before the OrgId column existed — it auto-seeded 327 hardcoded
Employees + 20 Vehicles (no OrgId) on every app startup whenever those tables were empty, directly
violating the Round 1 design decision that wiped data must be re-entered manually/via import. Fixed
by deleting the whole `ObodonDataSeeder` folder + its registration in `Program.cs` (root-cause
removal, not a patch). Separately fixed an unrelated frontend crash (`Layout.tsx`: `Activity` icon
used but not imported from `lucide-react`).
User then asked for the Employees "Import" flow to work properly, and revealed the intended UX was
never "manage all orgs' employees from one generic screen" — it's **per-organization**: an org's
responsible person opens their own organization, and manages employees (manual add + Excel import)
from inside that context. Implemented by extending the *existing* `?orgId=X&orgName=Y` cross-nav
pattern (already used by Buildings) rather than inventing a new one:
`OrganizationDetailPage.tsx` gained a 5th "Xodimlar" stat card + quick-access button navigating to
`/employees?orgId=X&orgName=Y`; `EmployeesPage.tsx` reads those params via `useSearchParams` and, when
present, locks the org filter to a fixed badge (no dropdown), pre-fills `orgId` on manual create,
hides the now-redundant "Tashkilot" table column, and replaces the old silently-no-op Import button
(disabled when `orgFilter` was 0/falsy — confusing, not broken) with one that shows an explicit error
banner if no org is in scope. Backend: `OrganizationEndpoints.cs` `GetById` now returns
`EmployeesCount` for the stat card. All three modules (backend `SmartCity.Api`, `frontend`, parent
`SmartCity`) committed separately, no Co-Author, after `npx tsc --noEmit` and `dotnet build` both
passed clean.

**Round 5 (2026-07-07, same day) — Excel import/export correctness audit across Obodonlashtirish:**
User asked to audit and fix Excel import/export correctness across all Obodonlashtirish-adjacent
parts (Employees + the 4 sub-modules: Qabristonlar/Loyihalar/Daraxtlar/Transport). Read every
`Features/Import/Modules/*ImportModule.cs`, `ImportService.cs`, `ColumnMapper.cs`, `ImportEndpoints.cs`
and the frontend `ExcelImport.tsx` + `ObodonlashtirishPage.tsx`/`EmployeesPage.tsx` export wiring.
The import pipeline itself (dedup-by-natural-key, OrgId scoping, fuzzy column mapping, script
transliteration, template generation) was already correct — no changes needed there. Found one real
bug, present identically in all 5 export endpoints: `GET .../export` never accepted an `orgId` query
parameter, unlike their sibling GET list endpoints which do. Effect: when a **global admin** filters
the on-screen list to one organization (via the `orgFilter` dropdown) and clicks Export, the
downloaded file silently contained **all organizations'** data, not just the filtered one — a
mismatch between what's shown and what's exported (org-scoped non-admin users were unaffected, since
they're already hard-filtered to their own org server-side). Fixed by adding `[FromQuery] int? orgId`
+ the same `else if (orgId.HasValue)` filter pattern already used in the GET list endpoints, to:
`EmployeeEndpoints.cs` `/export`, and `ObodonlashtirishEndpoints.cs` `/qabristonlar/export`,
`/loyihalar/export`, `/daraxtlar/export`, `/transport/export`. On the frontend, `downloadXlsx` was
duplicated verbatim in `EmployeesPage.tsx` and `ObodonlashtirishPage.tsx`; consolidated into one
version in `src/lib/api.ts` (`downloadXlsx(path, filename, params?)`) and wired all 5 Export buttons
to pass `{ orgId: orgFilter || undefined }` (or `lockedOrgId`-derived `orgFilter` on the Employees
page). Verified with `npx tsc --noEmit` and `dotnet build`, both clean; committed separately per
submodule + parent pointer bump, no Co-Author.

**Round 6 (2026-07-07, same day) — org type taxonomy + org-responsible workflow audit:**
User asked how to properly enter an Obodonlashtirish organization + its employees, then asked to
audit/improve: (1) organization type list, (2) the org-creation flow's fit with the district-branch
approach, (3) whether attaching a responsible person to an org matches "our style", (4) whether the
employee-adding flow is still correct. Investigated live via the claude-in-chrome browser extension
(logged in as seeded dev user `oybek@gmail.com` / `123456`, [Data/AppDbContext.cs](../backend/SmartCity.Api/Data/AppDbContext.cs) ~line 418).
Findings:
- Only 3 `OrganizationType` rows existed: Bog'cha, Maktab, Davlat tashkiloti — no Obodonlashtirish-specific
  type. Functionally this wasn't a blocker (any org type can hold Employees/Cemetery/etc. rows via
  OrgId — `OrganizationType` was never used to gate module data), but it meant no visual/list
  distinction for an Obodonlashtirish branch, and the type dropdown had nothing appropriate to pick.
- Real technical constraint discovered: `TelegramBotService.cs` hard-coded `o.TypeId == 3` twice
  (~line 324, 390) as "which orgs are selectable in the citizen-complaint bot" — adding a new type ID
  would have silently made it invisible to the bot's org picker unless this were generalized.
  Asked the user via AskUserQuestion whether the new Obodonlashtirish type should be citizen-facing
  in the bot — user said yes.
- Real bug found: `UsersPage.tsx`'s create/edit form allowed saving `Rol=Mas'ul` (`orgresponsible`)
  with `Tashkilot=— global —` (`orgId=0`/null) — this produces a "dead" account: per
  `ResolveScope()`, an orgresponsible user with no OrgId sees empty data everywhere. No client or
  server validation prevented it.
- Employee-adding flow (Round 4/5 work) verified still correct via live browser test — no changes
  needed there.

Implemented (all in one round, tsc+dotnet build clean, live-tested via browser then test data
deleted):
1. `OrganizationType.IsCitizenFacing` (bool) added — generalizes the old `TypeId==3` special-case.
   Seed: Bog'cha=false, Maktab=false, Davlat tashkiloti=true, new **"Obodonlashtirish boshqarmasi"**
   (Id=4, icon="tree", color=#16a34a) = true. Migration:
   `20260707103016_AddOrgTypeIsCitizenFacingAndObodonlashtirish`.
2. `TelegramBotService.cs` both `TypeId == 3` checks → `Type.IsCitizenFacing` — future new
   citizen-facing org types need zero bot code changes, just `IsCitizenFacing=true` in the seed/DB.
3. `UserEndpoints.cs` Create+Update: reject `role=="orgresponsible"` with no positive `OrgId`
   (`BadRequest`). `UsersPage.tsx`: Tashkilot field becomes required + red inline error + disabled
   Saqlash when role is Mas'ul and no org chosen (mirrors the org-locked Employees UX pattern from
   Round 5).
4. `OrganizationsPage.tsx` + `OrganizationDetailPage.tsx`: added `icon==='tree' → 🌳` case to the
   existing hardcoded icon-mapping ternary (pre-existing pattern, only mapped 'school'/'baby' before).

Full verified workflow to onboard a new district branch (documented for the user in this round):
**Infratuzilma → Tashkilotlar → + Qo'shish** (Turi=Obodonlashtirish boshqarmasi, Tuman=tanlangan
tuman) → **Foydalanuvchilar → + Qo'shish** (Rol=Mas'ul, Tashkilot=yangi filial) → that user (or admin)
opens **Tashkilotlar → [filial] → Xodimlar** card to manage employees (manual + Excel import), all
already scoped correctly from Round 5 work. See also [[architecture]].

**Round 7 (2026-07-07, same day) — district-list correction + per-org Employee schema audit + Employees page cascade/sort/pagination, all under a same-day production deadline:**
User reported the district list still had errors after live-testing and gave 4 tasks with an explicit
"today, production" deadline for Obodonlashtirish's first version:
1. **District-list correction** (supersedes Round 3's "15 of 16 districts" note): verified via
   WebSearch/Wikipedia/gazeta.uz that "Bo'z tumani" was officially renamed to "Bo'ston tumani" in 2019
   (fixed directly, high-confidence dated source), and that "Andijon tumani" is a real district distinct
   from Andijon shahar (confirmed via a `.gov.uz` hokimiyat page; fetched its real OSM polygon via
   Nominatim). "Qo'shtepa tumani" was genuinely ambiguous (absent from both en/uz Wikipedia district
   lists) — asked the user directly via AskUserQuestion; user confirmed it's a **shaharcha (settlement)
   inside Oltinko'l tumani**, not an independent district — removed from the canonical list, its one
   seeded MFY reassigned `District` to "Oltinko'l tumani". Migration `FixAndijonDistrictsList` (Mfy
   `district`/`name` UpdateData + new "Andijon tumani Markaziy" MFY row); `MyDistrictPage.tsx`
   `DISTRICT_COLORS`/`FALLBACK_POINTS` and `andijon-tumanlar.geojson` updated to match (now 16/16 real
   districts have OSM polygons, zero fallback points).
2. **Per-org-type Employee schema**: read the real source data in
   `DOCs/Tashkilotlardan olingan filelar/Obodonlashtirish/` (binary `.xls`/`.docx`, required installing
   `xlrd`/`python-docx` via `/c/Python314/python -m pip install` since the Read tool can't parse those
   formats) to find out what fields Obodonlashtirish brigade workers actually need. Finding: the
   existing generic `Employee` schema already covered nearly everything (name/position/birthdate/
   address/phone) — only 2 fields were genuinely Obodonlashtirish-specific: assigned street and assigned
   distance (meters) for field/brigade workers. Rather than building a full polymorphic per-org-type
   template engine same-day (out of scope for the deadline), added `Employee.AssignedStreet` (string?)
   and `Employee.AssignedDistanceM` (double?) as optional fields on the **shared** schema/import module —
   a deliberate YAGNI trade-off, explained to the user rather than silently decided.
3. **Auto org-detect on employee-add**: `EmployeesPage.tsx`'s create-modal already had the data
   (`form.orgId` pre-filled from `orgFilter`/`lockedOrgId` from Round 4) — just needed the UI to stop
   re-asking: when `lockedOrgId>0`, the Tashkilot field now renders as a read-only label instead of a
   dropdown.
4. **Cascading filter + full search + sort + pagination on `/employees`**: added `OrganizationType.Sector`
   (string, e.g. "Ta'lim"/"Obodonlashtirish"/"Boshqa") to group org types for a 3-level cascade
   (Bo'lim→Hudud→Tashkilot) in `EmployeesPage.tsx`, sourced from `GET /organizations/lookup` (extended
   additively with `sector`/`district`/`typeId` — verified safe since 5 existing frontend consumers only
   destructure `{id,name}`). Backend `GET /employees` got clamped pagination (`page=Math.Max(1,..)`,
   `pageSize=Math.Clamp(1,100)`), multi-column case-insensitive search (name/position/department/org
   name/phone), and a whitelisted `sortBy`/`sortDir` switch expression (never raw property-based
   ordering) — sortable via clickable `<th>` with ▲/▼ indicators.

**Process learnings from this round, worth repeating:**
- **New entity properties need a migration in the same sitting they're added**, or they silently break
  at runtime later. This round found *two* pre-existing entity changes from earlier in the session
  (`OrganizationType.Sector`, `Employee.AssignedStreet`/`AssignedDistanceM`) that had no corresponding
  migration — only surfaced as a live `42703: column ... does not exist` Postgres error during browser
  testing, not at `dotnet build` time (EF Core schema mismatches are a runtime-only failure).
  **Always run `dotnet ef migrations add` immediately after any entity property change, and verify by
  actually starting the app against a real DB before considering the change done** — a clean build proves
  nothing about migration state.
- **EF Core's `dotnet ef migrations add` bundles in unrelated non-deterministic seed diffs** (a
  `sensors.created_date = DateTime.UtcNow` seed value, and a `users.password_hash` bcrypt hash that gets
  a new random salt every time `HasData` is evaluated) alongside the real intended change. These must be
  manually stripped from the generated migration's `Up`/`Down` before committing — otherwise every
  future migration silently touches an unrelated sensor row and regenerates the seeded admin password
  hash (harmless functionally since bcrypt still validates the same plaintext, but pure noise and a
  latent trap for anyone reading the migration history looking for what actually changed).
- **Live-testing via the browser caught a real, unrelated pre-existing bug**: `EmployeesPage.tsx`'s save
  handler computed a null-safe `birthDate` into a local `d` object but then called
  `createMut.mutate(form)` (the un-sanitized original) instead of `createMut.mutate(d)` — so creating an
  employee with no birth date sent `birthDate: ""` and crashed the API with a 500
  (`JsonException`/`FormatException`, empty string isn't a valid `DateTime`). This bug pre-dated this
  round entirely but was invisible until an actual create-employee click was attempted in a live browser
  — reinforces that `dotnet build`/`tsc --noEmit` passing is necessary but not sufficient; only clicking
  through the actual feature surfaces this class of bug.
