---
name: Pending Bugs (2026-04-04)
description: Barcha buglar hal qilindi — production checklist qoldi
type: project
---

## ✅ BUG-A: Student — LessonsList bo'sh ko'rinadi — HAL QILINDI (2026-04-03)

**Sabab**: Gemini `LessonSessionService.cs` da barcha guruhlarni yuklap, memory-da filter qilgan.
  EF Core convention M2M (`LGroupUser`) inverse navigation populate bo'lmasa `enrolledGroupIds` bo'sh — jadval bo'sh.
**Fix**: `_unitOfWork.User.GetByIdWithGroupsAsync(currentId)` bilan student ning `Groups` navigation property
  to'g'ridan-to'g'ri yuklanadi. Natijada `enrolledGroupIds` to'g'ri to'ladi.

---

## ✅ BUG-B: Parent Dashboard bo'sh — "No children found" — HAL QILINDI (2026-04-03)

**Sabab**: `ParentDashboard.vue` camelCase field nomlarini ishlatgan (`dashboard.children`, `child.childId`, ...),
  lekin backend PascalCase qaytaradi (`Children`, `ChildId`, `ChildName`, ...).
**Fix**: Barcha field accesses PascalCase ga o'zgartirildi:
  `dashboard.Children`, `child.ChildId`, `child.ChildName`, `child.ChildUserID`,
  `child.TotalGroups`, `child.AttendancePercentage`, `child.AverageScore`, `child.Balance`,
  `child.PendingHomeworksCount`, `child.Groups`, `group.GroupId`, `group.GroupName`,
  `group.TeacherName`, `group.Route`, `group.Level`

---

## ✅ BUG-C: Teacher Dashboard — noto'g'ri field binding — HAL QILINDI (2026-04-03)

**Sabab**: `TeacherDashboard.vue` camelCase field nomlarini ishlatgan lekin backend PascalCase qaytaradi.
**Fix**: Barcha field accesses PascalCase ga o'zgartirildi:
  `dashboard.TotalGroups`, `dashboard.TotalStudents`, `dashboard.TodayLessonsCount`,
  `dashboard.PendingHomeworksCount`, `dashboard.TodayLessons`, `dashboard.PendingHomeworks`,
  `dashboard.MyGroups`, `dashboard.AverageAttendance`, `dashboard.CompletedLessonsTotal`,
  `lesson.LessonId`, `lesson.Topic`, `lesson.GroupName`, `lesson.LessonDate`,
  `lesson.HasHomework`, `lesson.TotalStudents`, `homework.HomeworkId`, `homework.Title`,
  `homework.GroupName`, `homework.SubmittedCount`, `row.GroupName`, `row.StudentsCount`,
  `row.AverageAttendance`, `row.NextLesson`, `row.GroupId`

---

## ✅ BUG-D: Student PaymentsList — barchasi "To'lanmagan" — HAL QILINDI (2026-04-04)

**Sabab**: `payments.ts` `mapPayment()` funksiyasi `p.PaymentType` va `p.PaymentStatus` ni to'g'ridan-to'g'ri
  saqlagan (`"Paid"` string), lekin `statusLabel()` funksiyasi numeric enum bilan solishtiradi
  (`PaymentStatus.Paid = 2`). `"Paid" === 2` → false → doim "To'lanmagan".
**Fix**: `payments.ts` ga `parsePaymentType()` va `parsePaymentStatus()` funksiyalari qo'shildi.
  Backend `JsonStringEnumConverter` dan kelgan string enum (`"Paid"`, `"Cash"`) ni
  frontend numeric enum ga (`PaymentStatus.Paid=2`, `PaymentType.Cash=1`) o'giradi.
**Fayl**: `iBOS_Front/src/api/payments.ts`

---

## ✅ BUG-E: Student Analytics — "Jami daromad" noto'g'ri label — HAL QILINDI (2026-04-04)

**Sabab**: `AnalyticsDashboard.vue` To'lovlar tabida `t('analytics.totalRevenue')` ("Jami daromad") va
  `t('analytics.monthlyRevenue')` ("Oylik daromad") labellarini ishlatgan — Student/Parent uchun noto'g'ri.
**Fix**: `useAuthStore` import qilindi, `paymentTotalLabel` va `paymentChartTitle` computed qo'shildi:
  - Student → "Jami to'lovlarim" / "To'lovlar tarixi"
  - Parent → "Farzandlar to'lovlari" / "Farzandlar to'lov tarixi"
  - Admin/Dev/CEO → avvalgidek "Jami daromad" / "Oylik daromad"
**Fayl**: `iBOS_Front/src/views/dashboard/components/AnalyticsDashboard.vue`, `i18n/index.ts`

---

## ✅ BUG-F: Parent Analytics — To'lovlar tabi 0 ko'rsatadi — HAL QILINDI (2026-04-04)

**Sabab**: `DashboardService.GetAnalyticsAsync()` da role filteringda `allUsers` ni farzandlar uchun
  filter qilingan (parent o'zi chiqib ketgan). Keyin payments blokida `allUsers.FirstOrDefault(u => u.Id == userId)`
  — parent topilmaydi → `childrenIds` bo'sh → hech qanday to'lov ko'rinmaydi.
**Fix**: Parent rol uchun `parentChildrenIds` ni `allUsers` filter qilinishidan OLDIN saqlanadi.
  Payments blokida esa `parentChildrenIds` qayta ishlatiladi — parent endi kerak emas.
**Fayl**: `iBOS_Back/iBOS_Back.Service/Services/Dashboard/DashboardService.cs`

---

## ✅ BUG-G: Parent Dashboard Attendance bo'sh — HAL QILINDI (2026-04-05)

**Sabab**: `DashboardService.GetAttendanceListAsync()` da `allUsers = GetAllAsync(ct)` Children navigation
  property ni yuklamagan. `parentUser?.Children` → bo'sh list → `childIds` empty → hech narsa qaytmagan.
**Fix**: `GetAllAsync(ct, u => u.Children)` — bitta SQL JOIN, tracking conflict yo'q, barcha rollar uchun xavfsiz.
**Fayl**: `iBOS_Back/iBOS_Back.Service/Services/Dashboard/DashboardService.cs` (line ~919)

---

## Keyingi vazifalar (Production):
1. **Production env** — `.env.production` + `appsettings.Production.json`
2. **Contabo VPS Linux deploy** — backend + frontend, Nginx, systemd
