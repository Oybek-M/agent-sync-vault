---
name: project-account-misattribution-20260911
description: "2026-09-11: saqlangan o'chirilgan/tahrir xabarlar boshqa akkauntlarga yozilib ketgan -- DB qo'lda tuzatildi (6279 qator), ildiz sabablar 14f5d0c0a8 da yopildi, BUILD va sinov kutilmoqda"
metadata: 
  node_type: memory
  type: project
  originSessionId: 25c9aa91-ce37-4b89-8936-66cf1c54b1e3
  modified: 2026-09-11T14:17:30.650Z
---

**Nima bo'ldi:** hozirgi akkaunt (1474449522) chatlaridagi (7053823996,
7815103103 va b.) saqlangan xabarlar UI'dan yo'qoldi -- DB'da ular
boshqa akkauntlar nomiga (1334067829, 7815174989, ...) yozilgan edi.

**DB tuzatish (bajarildi, tekshirildi):** A = 1059 user/chat qator, B =
5220 kanal backup qator hozirgi akkauntga o'tkazildi; hech narsa
o'chirilmadi. Zaxira: `customizationMainFolder\db\actioned_messages.db.pre-account-merge-20260911-181903.bak`,
undo: `account_merge_undo_20260911-183419.json` + scratchpad
`account_merge_restore.py` (faqat qiymati o'zgarmagan qatorlarni
qaytaradi). 52 peer ataylab qoldirildi (haqiqiy boshqa akkaunt chatlari,
Saved Messages, 777000 va h.k.).

**Ildiz sabablar (commit 14f5d0c0a8, origin/Oybek):**
1. Placeholder (Local + server ID) `_nonChannelMessages` ga kirardi va
   begona `updateDeleteMessages` uni topib DB'ga noto'g'ri yozardi.
2. Allaqachon o'chirilgan xabar qayta o'chirilganda marker'li matn va
   legacy qatorni o'zlashtirish.
3. `processNonChannelMessagesDeleted` oddiy INSERT -> dublikatlar.
4. `TryRecordBackgroundDelete` barcha akkauntlar text_cache'idan
   birinchisini olardi (2431 msg_id bir necha akkauntda uchraydi).
5. `addOlderSlice` bo'sh slice'da `loadDeletedMessages()` chaqirmasdi
   (7779845655 komilov chati butunlay bo'sh ko'rinardi).

**Hali ochiq:** account_id=0 da 824 deleted (154 user/chat peer) + 14110
backup qator qoldi -- ular HAR akkauntda "eski yozuv, akkaunt noma'lum"
belgisi bilan ko'rinadi. `GetCachedTextAndDate` hali `IN (0,?)`. Keyingi
navbat (user aytgan tartibda): RHI/media miltillash
(`experimental_options_rhi_off.json` tayyor, ilova YOPIQ holda),
perf qayta scan, tdata orphan ~2.5 GB tozalash.

**2026-09-11 kechqurun holati (PAUZA):** 19:04 build (`14f5d0c0a8`)
sinovda 3 chatni tikladi; docs `8fa738817c` + `f307dddc2f` da. Startda
~1 daqiqa qotish qoladi. 7.2.7 relizi (`tx64upd7002007`, 3 mirror)
user buyrug'i bilan YARIM YO'LDA TO'XTATILDI: GitHub mirror o'zgarmagan
(7.1.1), VPS mirrorlari TEKSHIRILMAGAN. User qarori: avval muammolarni
lokalda tuzatib, keyin qayta build + reliz. Keyingi ish tartibi user
tanlashini kutmoqda (taklif: startdagi qotish -> S1 miltillash -> 824
legacy -> readInboxTill).

**How to apply:** build'dan keyin user'dan 7053823996, 7815103103,
7779845655 chatlarini tekshirishni so'ra. DB'ga yozish faqat ilova yopiq
holda va zaxira + undo log bilan. [[feedback-tdata-downgrade-hazard]]
[[project-account-isolation-v10]] [[project-custom-mod-state]]
