---
name: bugs_deploy_publish_path
description: "dotnet publish noto'g'ri papkadan ishga tushirilsa, upload_backend.py eski build yuklaydi"
metadata: 
  node_type: memory
  type: project
  originSessionId: 2f639650-873e-477e-a845-d592784f5019
---

**Muhim deploy qoidasi:** Backend deploy qilishdan oldin `dotnet publish` albatta **repo root**dan (`iBOS_Back\`, loyiha ichiga kirmasdan) ishga tushirilishi kerak:

```
cd iBOS_Back
dotnet publish iBOS_Back\iBOS_Back.Server.csproj -c Release -o publish_output
```

**Why:** `scripts/upload_backend.py` doim `iBOS_Back\publish_output\` (repo root darajasida) dan o'qiydi. Agar `dotnet publish` `iBOS_Back\iBOS_Back\` (loyiha subfolder) ichidan `-o publish_output` bilan ishga tushirilsa, chiqindi `iBOS_Back\iBOS_Back\publish_output\` ga tushadi — bu butunlay boshqa, eski/stale papka. Natijada upload script eski build'ni yuklaydi, "deploy muvaffaqiyatli" xabari chiqsa ham VPS da yangi kod ishlamaydi.

2026-06-16 sessiyasida bu xato tufayli Gender filter fix bir necha marta "deploy qilindi" deyilgan, lekin productionda umuman ishlamagan — sabab aniqlanguncha vaqt ketdi.

**How to apply:** Har safar backend deploy qilishdan oldin, publish buyrug'ini ishga tushirgandan keyin natija papkasi yangi (`Get-ChildItem` / `ls -la` bilan timestamp tekshirish) ekanini va `iBOS_Back\publish_output\` (root darajada, NOT nested) joyda ekanini tasdiqlash kerak. Deploy'dan keyin productionda **real funksional tekshiruv** qilish kerak (shunchaki HTTP 200/401 emas, balki aniq filter/feature natijasi) — chunki server "active" bo'lishi kodning yangi ekanligini kafolatlamaydi.
