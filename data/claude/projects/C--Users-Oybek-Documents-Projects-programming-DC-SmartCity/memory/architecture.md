---
name: architecture
description: "Backend/frontend architecture patterns, RBAC, API conventions"
metadata: 
  node_type: memory
  type: project
  originSessionId: 651cdb8f-179e-4add-86a2-083223842700
---

## Backend (ASP.NET 8 Minimal API)

- Pattern: Vertical slice — `Features/{Entity}/EntityEndpoints.cs`
- BaseEntity: Id, IsActive, IsDeleted, CreatorId, CreatedDate, EditorId, EditedDate, DeletorId, DeletedDate
- Global query filter: `HasQueryFilter(x => !x.IsDeleted)` on all entities
- All list endpoints return `PagedResult<T>` = `{items, totalCount, page, pageSize, totalPages}`
- JWT flat login response: `{token, userId, name, email, role, orgId}`
- ESP32 anonymous: `POST /api/sensors/data`, `GET /api/sensors/device-token?serial=&secret=`
- Sensor online = IsActive && LastSeenAt within 5 minutes (checked via Redis)

## RBAC Roles (6 levels)
`developer > superadmin > admin > operator > viewer > orgresponsible`
- isGlobalAdmin = developer | superadmin
- isAdminUp = developer | superadmin | admin
- isOperatorUp = + operator
- orgresponsible = scoped to their own Organization only, full CRUD within it

## Org-based data scoping (added 2026-07-03)
See [[org_scoping_2026_07_03]] and the full doc `DOCs/ARXITEKTURA_Org_Scoping.md` for the pattern.
Quick facts: `ClaimsPrincipalExtensions.CanAccessOrg(orgId)` is the helper to use in any new
org-linked endpoint; `Organization.District` models per-district branches (flat model, not
parent/child); `OrgManage` policy = developer/superadmin/admin/orgresponsible for org-scoped CRUD.

## Frontend Structure
```
src/
  pages/     — 30+ pages (grew far beyond the original 9; check App.tsx routes for current list)
  components/ — Layout, Modal, Pagination, ProtectedRoute
  hooks/     — useJwtExpiry, usePermission
  store/     — auth.ts (Zustand)
  lib/       — api.ts (Axios)
  types/     — index.ts
```

## Key Types
- `Organization`: latitude/longitude, `responsible` string, `district` (added 2026-07-03)
- `MapMarker`: id, name, lat/lng, type, totalSensors, onlineSensors, status
- `DashboardStats`: orgs, buildings, rooms, sensors(total/online/offline), alerts, last24h avg
