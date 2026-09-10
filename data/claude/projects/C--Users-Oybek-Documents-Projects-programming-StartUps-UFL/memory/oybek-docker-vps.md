---
name: oybek-docker-vps
description: "Oybek Docker'da tajribasiz; UFL VPS deploy holati va ulanish usuli (Contabo, ufl.ibos.uz)"
metadata: 
  node_type: memory
  type: project
  originSessionId: af5098fe-d0c4-465b-9087-2ba97272053f
---

Oybek **Docker bilan tajribasi kam** (Windows'da Docker Desktop bor). UFL bilan bog'liq Docker qismlarini **aniq, qadam-baqadam, copy-paste buyruqlar** bilan berish kerak.

**UFL VPS holati (2026-07-17 holatiga):** allaqachon deploy qilingan va **production'da ishlab turibdi** — `https://ufl.ibos.uz`, Nginx + Basic Auth (`ufl-team`) + Let's Encrypt HTTPS orqasida. Bu **umumiy (shared) Contabo VPS** — bir nechta boshqa production xizmat (iBOS CRM, SmartCRM, AkifMarketCRM, profenglish, ibos_info) bir xil serverda ishlaydi, shuning uchun UFL'ga tegishli bo'lmagan narsalarga (boshqa nginx site'lar, global ufw) tegilmasligi kerak.

**Ulanish:** `ssh -i ~/.ssh/ufl_vps_deploy root@109.199.108.248` (bu key 2026-07-17'da UFL deploy uchun maxsus yaratilgan, `~/.ssh/ufl_vps_deploy.pub` VPS'ning `~/.ssh/authorized_keys`iga qo'shilgan). Loyiha: `/var/www/ufl` (haqiqiy git clone, GitHub deploy-key orqali — repo private, `git@github`ga oddiy https bilan kirib bo'lmaydi).

**Yangilash:** `ssh -i ~/.ssh/ufl_vps_deploy root@109.199.108.248 "cd /var/www/ufl && git pull && docker compose build && docker compose up -d web"`.

**Why:** u texnik tomondan hech qanday muammo bo'lishini istamaydi, shuning uchun Docker-first va endi to'liq avtomatlashtirilgan git-pull workflow tanlandi. Umumiy serverda boshqa jamoa xizmatlarini buzmaslik — ehtiyotkorlik talab qiladi (masalan ufw butun server uchun hali yoqilmagan, ataylab tegilmadi — [[ufl-project]]ga alohida qaror sifatida yozilgan).

**How to apply:** Kelgusi VPS ishlarida avval yuqoridagi ulanish buyrug'ini sinab ko'r (key allaqachon bor), qayta SSH key/parol so'rashning hojati yo'q — faqat parol o'zgargan yoki key yo'qolgan bo'lsa qayta so'ra.
