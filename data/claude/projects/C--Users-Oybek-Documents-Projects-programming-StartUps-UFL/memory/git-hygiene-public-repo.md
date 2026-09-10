---
name: git-hygiene-public-repo
description: "UFL repo keyin PUBLIC bo'ladi — credential/data hech qachon git'ga tushmasin"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: af5098fe-d0c4-465b-9087-2ba97272053f
---

UFL repo hozir **private**, lekin Oybek uni **keyinroq aniq public qiladi**. Shuning uchun **birinchi kundan** hech qanday maxfiy narsa git'ga commit qilinmasligi kerak.

**Why:** public bo'lganda credential sizishi (xavfsizlik) va kitob datasi ochilishi (mualliflik huquqi) muammo bo'ladi. Oybek boshqa loyihalarini ham public qilyapti — bu qoida ularga ham tegishli.

**How to apply:**
- `.gitignore` MAJBURIY quyidagilarni chiqarib tashlasin: `.env`, har qanday secret/token (HF token, VPS/web parollari), `data/` (input/output/rejected/reports — kitob matni!), `models/` (tokenizer, katta fayllar), `*.db`/SQLite, cache.
- Faqat **kod + docs + `.env.example`** (placeholder qiymatlar) commit qilinadi.
- Real server IP/domain/parol hech qachon commit'da bo'lmasin (docs'da `example.uz`, `SERVER_IP` kabi placeholder).
- Har commit oldidan: maxfiy narsa qo'shilmaganiga ishonch hosil qil.

Repo: `Oybek-M/UFL-cpt-data-extractor` (private, gh CLI orqali `Oybek-M` akkaunti). Commit+push cadence: har faza/task checkpoint'ida. [[ufl-project]] [[oybek-docker-vps]]
