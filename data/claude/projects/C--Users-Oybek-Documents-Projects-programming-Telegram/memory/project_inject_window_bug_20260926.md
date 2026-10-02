---
name: project-inject-window-bug-20260926
description: "Tiklangan xabarlar ko'rinmasligi VA tartibi buzilishi: bitta ildiz sabab -- loadDeletedMessages da yuklangan oyna darvozasi yo'q edi"
metadata:
  node_type: memory
  type: project
---

2026-09-26, laptop. Sinovda topilgan KRITIK xato. Peer `7053823996`
("Mastura | A"): bazada 615 ta `deleted` yozuv (2026-07-11..08-24),
log'da `injected 579`, ekranda esa avval UMUMAN ko'rinmadi, keyin
qayta ishga tushirgandan so'ng TARTIBI BUZILGAN holda ko'rindi:
sentabr -> iyul/avgust -> yana sentabr.

**Ikkala simptom bitta ildizdan.** `History::loadDeletedMessages()`
xabarni yuklangan OYNAni hisobga olmasdan bloklarga qo'yardi.

Zanjir (hammasi kod o'qib tasdiqlangan, taxmin emas):
1. `getReadyFor()` chat ochilganda `clear(ClearType::Unload)` chaqiradi.
   U FAQAT `blocks.clear()` qiladi -- xabar obyekti `owner()` xaritasida
   TIRIK qoladi, lekin `mainView()` ni yo'qotadi (ekranda yo'q).
2. `checkLocalMessages()` bloklarga faqat `_clientSideMessages` ni
   qaytaradi. Inject qilingan xabarlar u yerda YO'Q va yozib ham
   bo'lmaydi: `registerClientSideMessage()` da
   `Expects(IsClientMsgId(item->id))` bor, bizning yozuvlar esa
   HAQIQIY server ID'laridan foydalanadi (387842...).
3. `loadDeletedMessages()` da `if (owner().message(...)) continue;` --
   ya'ni "mavjud" deb o'tkazib yuborardi. Natijada restart'gacha
   ko'rinmasdi.
4. `addCreatedOlderSlice()` serverdan kelgan eski bo'lakni SHARTSIZ
   `startBuildingFrontBlock()` bilan OLD blokka qo'yadi. Iyul/avgust
   xabarlarimiz allaqachon old blokda bo'lsa, sentabr xabarlari
   ularning OLDIGA tushadi -> tartib buziladi.

**Tuzatish (`history.cpp`, 2026-09-26):**
- `checkLocalMessages()` dagi `goodDate()` qoidasi AYNAN takrorlandi:
  `windowFirstDate`/`windowLastDate` + `inLoadedWindow()`. Oynadan
  tashqaridagi yozuv YARATILMAYDI (`skippedWindow`). Yaratib qo'ysak
  3-banddagi shart uni abadiy topib turardi.
- Mavjud, lekin `mainView()` ni yo'qotgan xabar (oyna ichida bo'lsa)
  bloklarga QAYTARILADI (`reinserted`).
- LOG ga `reinserted` va `window` qo'shildi -- "nega ko'rinmayapti?"
  savoliga log'dan javob topilsin.
- `isEmpty()` da hammasi huquqli: (a) `blocks.front()` yiqilishdan
  saqlanadi, (b) A13 holati (butun chat o'chirilgan) saqlanadi.

**Nega o'zini-o'zi tiklaydi:** `addOlderSlice()`/`addNewerSlice()`
oxirida `loadDeletedMessages()` qayta chaqiriladi. Server eski xabar
bermasa `_loadedAtTop = true` bo'ladi, `windowFirstDate` 0 ga aylanadi
-- barcha eski yozuvlar huquqli bo'lib to'g'ri sana tartibida tushadi.

**Yo'l-yo'lakay:** `History::clear()` boshida manba kodga tushib qolgan
AI qoralama izohi (`// (I will read the function first...)`) olib
tashlandi. U `e9c42187fa` (2026-03-28, Saidjon) commitidan kelgan edi.

**BUILD:** `9302f1e8a3`, 2026-09-26 14:28:23 -> 14:37:53 (9.5 daq),
ExitCode 0, 0 xato, 18 zararsiz ogohlantirish. `origin/Oybek` ga push
qilindi. Exe `out\Release\Telegram.exe` da tayyor, HALI O'RNATILMAGAN
(Telegram ochiq turgani uchun). QO'LDA SINOV QOLDI.

**Sinovda qaraladigan narsa:** peer 7053823996 chatida iyul-avgust
xabarlari 10.09 dan OLDIN, to'g'ri sana tartibida chiqsin; boshqa chatga
o'tib qaytilganda YO'QOLMASIN. Log'da yangi maydonlar:
`reinserted N` va `window N`.

**QO'LDA SINOV (2026-09-26 14:42) -- 90% mos, LEKIN DIQQAT:**
Foydalanuvchi iyul-avgust xabarlarini ko'rdi va boshqa chatga o'tib
qaytganda ular joyida qoldi. AMMO log'da `reinserted` va `window`
sonlari **0 bo'lib qoldi** -- ya'ni T47 tuzatishi bu seansda UMUMAN
ishga tushmagan. Chat ochilganda `clear(Unload)` chaqirilmagan (inject
qilingan xabarning `mainView()` bor edi -> `isReadyFor()` true).
**Shuning uchun yaxshilanishni bu tuzatishga bog'lab BO'LMAYDI.**
Qoldiq muammolar (ba'zan tartib chalkash, ba'zida o'zim yozgan xabarlar
qolib ketadi) dastlabki nuqsonning o'zi bo'lishi ehtimoli yuqori.
Ochiq task: `docs/NEXT_TASKS.md` -> **A22** (past prioritet, resurs
bo'lganda). Keyingi tekshirish nuqtalari o'sha yerda yozilgan:
`insertMessageToBlocks()` SANA bo'yicha qo'yadi, Telegram esa msg_id
tartibida saqlaydi; `is_out` shoxobchasi; `skipped empty 36`.

**Why:** log "injected 579" deb turib ekranda hech nima yo'qligi
chalg'ituvchi -- xabar obyekti YARATILGAN, faqat ko'rinishda emas.
Log'dagi `injected` soni ko'rinishni ISBOTLAMAYDI.

**How to apply:** shunga o'xshash "bazada bor, ekranda yo'q" holatda
avval `mainView()` ni va yuklangan oynani tekshir, DB'ni emas.
[[project-build-20260926-batch]] [[project-custom-mod-state]]
