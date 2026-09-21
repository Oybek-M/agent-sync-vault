---
name: xalqaro-kanal-sekin
description: Uy interneti ichki yo'nalishda 729 Mbit/s, lekin GitHub'dan atigi 75-135 KB/s - katta yuklashlarni bo'laklash kerak
metadata:
  type: reference
---

2026-09-21 da o'lchangan (taxmin emas):

| | Toshkent (Speedtest) | GitHub |
|---|---|---|
| Ping | 10 ms | ~100 ms |
| Tezlik | 729 Mbit/s | **75-135 KB/s** |

Speedtest Toshkentdagi serverga ulanadi va faqat ichki kanalni o'lchaydi.
Muammo uy internetida emas — **xalqaro tranzitda**.

**Qanday qo'llash:** GitHub'dan katta narsa olishda bir bo'lakli
`git clone` ishlatmang — uzilsa noldan boshlanadi (282 MB'lik klon 65% da
uzilib, hammasi yo'qolgan). O'rniga: `--depth 1` sayoz klon (kichik,
tugash ehtimoli yuqori), keyin `git fetch --deepen N` bo'laklari — har bir
tugagan bo'lak saqlanadi. Submodullar uchun `submodule update` ham
uzilgan joyidan davom etadi. tdesktop (26729 commit + 39 submodul) aynan
shu usulda 3 soatda olindi.

Microsoft/VS serverlari GitHub'dan tezroq — ularni alohida baholang.
