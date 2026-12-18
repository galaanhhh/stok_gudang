---
name: "Tactile Soft-Minimalist Studio UI"
source_project: "Warehouse Inventory Mobile App (projects/14716615121052321230)"
design_system: "Gudang Studio — Design System"
description: "Airy, tactile, soft-minimalist studio interface for Aplikasi Stok Gudang dan Permintaan Barang (Mobile Android — Flutter) with cool ice-blue containers, crisp white cards, hairline borders, jet-black CTAs, and a signature periwinkle FAB."
---

# Design System — Gudang Studio

Dokumen ini diekstrak dari proyek Stitch **Warehouse Inventory Mobile App** (`projects/14716615121052321230`, Design System: *Gudang Studio — Design System*).

## 1. Gambaran Umum

- **Aplikasi Target:** Aplikasi Stok Gudang dan Permintaan Barang (Mobile Android — Flutter)
- **Arah Visual:** Antarmuka *soft-minimalist* yang lega dan taktil untuk staf gudang dan pemohon inventaris. Mengutamakan keterbacaan yang tenang, pemindaian barcode cepat, serta pelacakan status yang jelas menggunakan kontainer *ice-blue*, kartu putih bersih, garis tepi *hairline*, tombol CTA hitam pekat (*jet-black*), dan FAB *periwinkle*.

---

## 2. Palet Warna (Colors)

Palet ini memadukan kanvas *lavender-gray* sejuk (`#F3F4F8`) dengan kartu putih murni (`#FFFFFF`) dan kontainer hero/metrik *ice-blue* (`#EBF0F7`). Penekanan interaktif menggunakan tombol pil hitam pekat (`#111318`) dan FAB *periwinkle* (`#7B68EE`), sementara badge status memakai warna pastel yang mudah dibaca.

| Token | Hex | Peran / Penggunaan |
| :--- | :--- | :--- |
| `primary` | `#111318` | Tombol CTA utama (pil hitam pekat) |
| `on-primary` | `#FFFFFF` | Teks/ikon di atas `primary` |
| `fab` | `#7B68EE` | Floating Action Button & fokus ring / aksen scanner |
| `fab-icon` | `#FFFFFF` | Ikon di atas `fab` |
| `surface` | `#F3F4F8` | Latar belakang kanvas utama aplikasi |
| `on-surface` | `#14161B` | Teks dan ikon utama di atas `surface` |
| `surface-card` | `#FFFFFF` | Latar belakang kartu, bottom navigation bar, tombol sekunder |
| `on-surface-card` | `#14161B` | Teks dan ikon di atas `surface-card` |
| `surface-hero` | `#EBF0F7` | Header hero atas, tile metrik, latar thumbnail ikon SKU |
| `on-surface-hero` | `#14161B` | Teks dan ikon di atas `surface-hero` |
| `surface-input` | `#EDF1F7` | Latar belakang field input teks/sandi & hover state kartu |
| `on-surface-input` | `#14161B` | Teks input di atas `surface-input` |
| `avatar-bg` | `#DCE6F2` | Latar belakang avatar inisial & badge peran (`Staf`) |
| `on-avatar` | `#1E293B` | Teks/ikon di atas `avatar-bg` & ikon metrik |
| `ink-secondary` | `#667085` | Teks sekunder, subjudul, metadata, label tab nonaktif |
| `ink-muted` | `#98A2B3` | Placeholder input dan teks tersier |
| `border-hairline` | `#E6E8EE` | Garis tepi tipis (`1px`) kartu, input, pemisah bottom nav |
| `border-pill` | `#D0D5DD` | Garis tepi tombol pil sekunder |
| `scrim` | `#0F1115` | Lapisan overlay gelap (speed-dial / dialog) |

### Warna Status Semantik

| Status | Token Background | Hex BG | Token Teks | Hex Teks |
| :--- | :--- | :--- | :--- | :--- |
| **Diajukan** (Pending) | `status-pending-bg` | `#F5DFC9` | `status-pending-text` | `#4A3520` |
| **Disetujui** (Approved) | `status-approved-bg` | `#DCE9F8` | `status-approved-text` | `#1D4ED8` |
| **Diterima** (Received) | `status-received-bg` | `#DCEEEB` | `status-received-text` | `#115E59` |
| **Ditolak** (Rejected) | `status-rejected-bg` | `#FADBD8` | `status-rejected-text` | `#991B1B` |

```yaml
colors:
  primary: "#111318"
  on-primary: "#FFFFFF"
  fab: "#7B68EE"
  fab-icon: "#FFFFFF"
  surface: "#F3F4F8"
  on-surface: "#14161B"
  surface-card: "#FFFFFF"
  on-surface-card: "#14161B"
  surface-hero: "#EBF0F7"
  on-surface-hero: "#14161B"
  surface-input: "#EDF1F7"
  on-surface-input: "#14161B"
  avatar-bg: "#DCE6F2"
  on-avatar: "#1E293B"
  ink-secondary: "#667085"
  ink-muted: "#98A2B3"
  border-hairline: "#E6E8EE"
  border-pill: "#D0D5DD"
  scrim: "#0F1115"
  status-pending-bg: "#F5DFC9"
  status-pending-text: "#4A3520"
  status-approved-bg: "#DCE9F8"
  status-approved-text: "#1D4ED8"
  status-received-bg: "#DCEEEB"
  status-received-text: "#115E59"
  status-rejected-bg: "#FADBD8"
  status-rejected-text: "#991B1B"
```

---

## 3. Tipografi (Typography)

Menggunakan font sans-serif geometris/humanis **Plus Jakarta Sans** di seluruh peran tampilan, judul, isi, dan metadata. Angka pada metrik, kode SKU, dan jumlah unit wajib menggunakan `tabular-nums` (`FontFeature.tabularFigures()` di Flutter) agar sejajar secara vertikal.

| Token | Font Family | Ukuran | Weight | Line Height | Letter Spacing |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `display-greeting` | Plus Jakarta Sans | `28px` | `400` (Regular) | `34px` (`1.21`) | `-0.02em` (`-0.56px`) |
| `hero-prompt` | Plus Jakarta Sans | `26px` | `400` (Regular) | `32px` (`1.23`) | `-0.02em` (`-0.52px`) |
| `headline-lg` | Plus Jakarta Sans | `20px` | `600` (SemiBold) | `26px` (`1.30`) | `-0.01em` (`-0.20px`) |
| `section-title` | Plus Jakarta Sans | `15px` | `600` (SemiBold) | `20px` (`1.33`) | `0em` |
| `metric-value` | Plus Jakarta Sans | `15px` | `700` (Bold) | `20px` (`1.33`) | `0em` |
| `card-title` | Plus Jakarta Sans | `14px` | `600` (SemiBold) | `20px` (`1.43`) | `0em` |
| `body-sm` | Plus Jakarta Sans | `12px` | `500` (Medium) | `16px` (`1.33`) | `0em` |
| `meta-xs` | Plus Jakarta Sans | `11px` | `400` (Regular) | `16px` (`1.45`) | `0em` |
| `badge-xs` | Plus Jakarta Sans | `10px` | `600` (SemiBold) | `14px` (`1.40`) | `0.01em` (`0.10px`) |

```yaml
typography:
  display-greeting:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 28px
    fontWeight: 400
    lineHeight: 34px
    letterSpacing: -0.02em
  hero-prompt:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 26px
    fontWeight: 400
    lineHeight: 32px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: -0.01em
  section-title:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 15px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0em
  metric-value:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 15px
    fontWeight: 700
    lineHeight: 20px
    letterSpacing: 0em
  card-title:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0em
  body-sm:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0em
  meta-xs:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 11px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0em
  badge-xs:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 10px
    fontWeight: 600
    lineHeight: 14px
    letterSpacing: 0.01em
```

---

## 4. Aturan Tata Letak & Jarak (Layout & Spacing)

- **Grid & Viewport:** Grid tunggal *mobile-first* (referensi lebar `390px`), padding horizontal layar `16px` (`screen-x`), jarak antar kartu/grid `10px–12px`, dan jarak antar section utama `20px`.
- **Navigasi Bawah:** Bottom navigation bar setinggi `68px` (`nav-height`) dengan ruang scroll bawah yang memadai (`96px` / `pb-24`).

| Token | Nilai | Penggunaan Umum |
| :--- | :--- | :--- |
| `xs` | `4px` | Jarak ikon-teks rapat, padding vertikal badge |
| `sm` | `8px` | Padding internal kecil, jarak label ke input, gap badge |
| `gap` | `10px` | Gap antar kolom pada grid 2x2 metrik & grid pintasan cepat |
| `md` | `12px` | Padding kartu metrik, jarak antar kartu transaksi, padding horizontal badge |
| `screen-x` | `16px` | Padding horizontal layar, padding kartu transaksi & form |
| `lg` | `20px` | Jarak antar section, padding kartu form login, padding atas hero header |
| `xl` | `24px` | Padding vertikal layar, padding bawah hero header, padding horizontal tombol |
| `2xl` | `28px` | Spasi besar ekstra |
| `nav-height` | `68px` | Tinggi tetap bottom navigation bar |

---

## 5. Bentuk & Sudut (Shapes / Border Radius)

| Token | Nilai | Penggunaan |
| :--- | :--- | :--- |
| `tile` | `12px` | Input teks/sandi & kotak thumbnail ikon barang (`44x44` / `48x48`) |
| `metric` | `14px` | Kartu metrik ringkasan (`2x2`) |
| `card` | `16px` | Kartu pintasan cepat & kartu interaktif standar |
| `confirm` | `20px` | Kartu login, ikon logo login (`64x64`), kartu konfirmasi transaksi |
| `hero` | `28px` | Sudut bawah panel hero header *ice-blue* |
| `full` | `9999px` | Tombol utama/sekunder pill, status badge, avatar, tombol ikon bundar |

---

## 6. Elevasi & Kedalaman (Elevation & Depth)

- **Flat-first aesthetic:** Hirarki visual dibangun lewat border tipis `1px solid #E6E8EE` (`border-hairline`) dan kontras tonal permukaan (`#FFFFFF` di atas `#F3F4F8` dan `#EBF0F7`), tanpa drop shadow berat.
- **Shadow Terbatas:** Hanya tombol melayang melingkar (tombol scan hero dan FAB *periwinkle* tengah) yang memakai bayangan ambient lembut: `0 4px 14px rgba(17, 19, 24, 0.08)`.
- **Larangan:** Jangan menggunakan *backdrop blur* atau *glassmorphism* pada kartu maupun header.

---

## 7. Gerak & Mikro-interaksi (Motion)

| Token | Durasi | Delay | Kurva (Timing Function) | Penggunaan |
| :--- | :--- | :--- | :--- | :--- |
| `state-change` | `100ms` | `0ms` | `ease-out` | Tekan tombol, toggle pill, hover state |
| `surface-enter` | `220ms` | `0ms` | `cubic-bezier(0.2, 0, 0, 1)` | Kemunculan scrim & komponen baru |
| `surface-exit` | `150ms` | `0ms` | `cubic-bezier(0.3, 0, 1, 1)` | Penutupan overlay/dialog |

---

## 8. Strategi Konten & Terminologi

- **Bahasa:** Terminologi operasional Bahasa Indonesia yang ringkas dan jelas (`Permintaan`, `Stok Barang`, `Scan Barcode`, `Ajukan`, `Diajukan`, `Disetujui`, `Diterima`, `Ditolak`).
- **Kapitalisasi:** *Title Case* untuk label navigasi, tombol aksi, dan badge status; *Sentence case* untuk sapaan dan teks petunjuk pencarian/input.
- **Angka & SKU:** Selalu gunakan `tabular-nums` untuk SKU, jumlah unit, dan angka ringkasan (mis. `SKU-8841`, `5 Rim · 09 Des 2026`).
