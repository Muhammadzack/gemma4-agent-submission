# Gemma 4 Developer Agent — siapkan submission

Kerangka `submission.zip` untuk kompetisi
[Google - The Gemma 4 Developer Agent Competition](https://www.kaggle.com/competitions/gemma-4-developer-agent).

## Isi folder ini

| File | Fungsi |
|---|---|
| `agent.yaml` | Root Agent Config ADK: model, instruction (via `!include`), sampling config, tools harness, dan sub-agent `code_analyzer` sebagai AgentTool |
| `configs/sampling.yaml` | Temperature/top_p/top_k/max_output_tokens — dimuat via `!include` |
| `prompts/system.md` | Instruksi utama agen SWE: aturan keras (wajib `submit_patch()`, diff minimal, jangan ubah test) + alur kerja 6 fase dengan alokasi waktu, tangga "salvage" saat fix macet, dan self-review diff sebelum submit |
| `sub_agents/code_analyzer.yaml` | Sub-agent read-only untuk pemetaan repo (graph tools + grep baca-saja), `include_contents: none` agar konteks tetap kecil |
| `skills/repo_navigation/` | SKILL.md + 4 script bash (`map_repo.sh`, `find_symbol.sh`, `run_tests.sh`, `review_diff.sh`) + resource heuristik navigasi repo (termasuk tabel perintah test per bahasa dan pola bug umum) |
| `package.py` | Mengemas semuanya jadi `submission.zip` dengan `agent.yaml` di root |

## Langkah mengirim

1. Naikkan seluruh isi folder ini ke **Kaggle notebook** yang menempel ke kompetisi
   (menu Add Input / Upload — atau salin isi file satu per satu di notebook).
   Catatan: notebook untuk L4x4 **harus internet dimatikan**.
2. Di notebook: `python3 package.py` → menghasilkan `submission.zip`.
3. Submit ke kompetisi sebelum **2 Des 2026, 23:59 UTC**. Ingat batas submission
   harian — sisakan waktu untuk satu percobaan perbaikan kalau versi pertama gagal
   validasi.
4. Pilih dua submission final terbaik di halaman My Submissions sebelum tenggat.

## Hal yang perlu dicek ulang terhadap `HARNESS_README.md`

Kerangka ini disusun dari halaman Overview kompetisi dan referensi resmi
[Agent Config ADK](https://adk.dev/api-reference/agentconfig/), **bukan** dari
`HARNESS_README.md` di dataset kompetisi (file itu butuh akses dataset). Yang
wajib ditegaskan di sana sebelum submit:

- Cara tepat mereferensikan tools harness di `agent.yaml` (di sini dipakai
  `name: run_command`, dst. — kemungkinan benar karena tools itu bernama demikian,
  tapi format eksaknya ada di HARNESS_README).
- Apakah `run_skill_script` dan `load_skill_resource` perlu dikonfigurasi eksplisit.
- Field `eval_config.yaml` bila ingin membatasi waktu per tugas (opsional; tidak
  disertakan di zip ini).
- Nama model persis di `kaggle.com/models/google/gemma-4` — `agent.yaml` memakai
  `gemma-4-12b-it-qat-w4a16-ct` (varian terkuat yang realistis untuk prompt-only).
  Untuk bonus $10.000 Small Model, ganti di `agent.yaml` DAN
  `sub_agents/code_analyzer.yaml` ke `gemma-4-e4b-it-qat-w4a16-ct` atau
  `gemma-4-e2b-it-qat-w4a16-ct` — semua agent wajib satu model yang sama.

## Peningkatan lanjutan (kalau sempat)

- **LoRA adapter**: fine-tune di notebook Kaggle (T4x2/P100 memakai kuota lebih
  hemat daripada L4x4), taruh hasilnya di `adapters/<nama>/` dengan
  `adapter_config.json` + `adapter_model.safetensors`, lalu tambahkan
  `adapter: <nama>` pada agent di YAML. Latih dari trace agen dasar yang berhasil
  memperbaiki issue (paling efektif: RL/pendistilasan dari episode sukses).
- **Skill tambahan** per bahasa/kerangka test (pytest/jest/go test) dengan script
  `run_tests.sh` yang memanggil target test secara terbatas.
