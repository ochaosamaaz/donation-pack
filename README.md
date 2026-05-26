# DONATION IDR PACK

Sistem donasi lengkap untuk **Roblox Map** dengan integrasi platform donasi Indonesia.

---

## FITUR UTAMA

| Fitur | Deskripsi |
|-------|-----------|
| **Compatible Platforms** | Saweria, Socialbuzz, Bagi-Bagi |
| **Easy Config** | Konfigurasi mudah: effect ON/OFF, API keys, dll |
| **Auto Update Leaderboard** | Leaderboard All-Time otomatis update |
| **Leaderstats** | Total donasi & jumlah donasi di player stats |
| **Daily Top Spender** | Screen auto-update top donatur harian |
| **Donation Effects** | 5 tier effect visual di player (Sparkle, Fire, Rainbow, Galaxy, Legendary) |
| **Test Page + Login** | Web dashboard untuk monitoring server per client |
| **Full Admin Commands** | Command lengkap khusus admin |

---

## STRUKTUR PROJECT

```
donation-pack/
├── src/
│   ├── ServerScriptService/
│   │   ├── DonationConfig.lua      # Konfigurasi utama (API keys, settings)
│   │   ├── DonationHandler.lua     # Handler utama donasi + leaderstats
│   │   ├── LeaderboardManager.lua  # All-time & daily leaderboard
│   │   ├── EffectsManager.lua      # Effect visual per tier donasi
│   │   ├── AdminCommands.lua       # Full admin commands
│   │   ├── WebhookHandler.lua      # Polling donasi dari middleware
│   │   └── EventsSetup.lua        # Setup RemoteEvents
│   ├── ReplicatedStorage/
│   │   └── DonationEvents.lua      # Remote Events reference
│   └── StarterPlayerScripts/
│       └── DonationClient.lua      # Client-side UI & notifications
├── web-dashboard/
│   ├── index.html                   # Login page + dashboard UI
│   ├── app.js                       # Dashboard logic
│   ├── server.js                    # Middleware server (Node.js)
│   └── package.json                 # Dependencies
└── README.md
```

---

## INSTALASI

### 1. Setup Middleware Server

```bash
cd web-dashboard
npm install
npm start
```

Server akan berjalan di `http://localhost:3000`

**Deploy ke hosting** (Vercel, Railway, Render, dll) lalu catat URL-nya.

### 2. Setup di Roblox Studio

1. **Enable HttpService**: Game Settings > Security > Allow HTTP Requests ✅
2. **Copy scripts** ke lokasi yang sesuai:
   - `src/ServerScriptService/*` → ServerScriptService
   - `src/StarterPlayerScripts/*` → StarterPlayerScripts
3. **Edit `DonationConfig.lua`**:
   - Isi API key platform donasi
   - Isi `AdminUserIds` dengan UserId kamu
   - Ganti `ServerSecret` dengan string random
   - Ganti `YOUR_MIDDLEWARE_URL` di WebhookHandler dengan URL middleware kamu

### 3. Setup Webhook di Platform Donasi

| Platform | Webhook URL |
|----------|-------------|
| Saweria | `https://YOUR-SERVER.com/webhook/saweria` |
| Socialbuzz | `https://YOUR-SERVER.com/webhook/socialbuzz` |
| Bagi-Bagi | `https://YOUR-SERVER.com/webhook/bagibagi` |

### 4. Setup In-Game Leaderboard Screens (Opsional)

Buat Part dengan nama:
- `AllTimeLeaderboard` → dengan SurfaceGui berisi Frame "ListFrame"
- `DailyLeaderboard` → dengan SurfaceGui berisi Frame "ListFrame"

Script akan otomatis mengisi data leaderboard.

---

## KONFIGURASI

Edit file `DonationConfig.lua`:

```lua
-- Platform API Keys
Config.Platforms = {
    Saweria = {
        Enabled = true,
        APIKey = "YOUR_KEY_HERE",
    },
    -- ...
}

-- Effect Tiers (IDR)
Config.Effects.Tiers = {
    {MinAmount = 1000,    EffectName = "Sparkle",   Duration = 5},
    {MinAmount = 10000,   EffectName = "Fire",      Duration = 8},
    {MinAmount = 50000,   EffectName = "Rainbow",   Duration = 12},
    {MinAmount = 100000,  EffectName = "Galaxy",    Duration = 15},
    {MinAmount = 500000,  EffectName = "Legendary", Duration = 20},
}

-- Admin UserIds
Config.Admin.AdminUserIds = { 123456789 }
```

---

## ADMIN COMMANDS

Prefix default: `!`

| Command | Deskripsi |
|---------|-----------|
| `!testdono [name] [amount] [msg]` | Kirim test donasi |
| `!toggleeffect` | Toggle effect ON/OFF |
| `!reset [alltime\|daily]` | Reset leaderboard |
| `!announce [message]` | Kirim announcement ke semua player |
| `!kick [player] [reason]` | Kick player |
| `!addadmin [player]` | Tambah temp admin |
| `!removeadmin [player]` | Hapus temp admin |
| `!serverstatus` | Lihat status server |
| `!shutdown [delay]` | Shutdown server |

---

## WEB DASHBOARD

Tiap user/map client punya page sendiri untuk monitoring:

1. Buka `https://YOUR-SERVER.com`
2. Login dengan **Server Secret** dan **Job ID** dari Roblox
3. Fitur dashboard:
   - Real-time server status
   - Kirim test donation
   - Lihat leaderboard
   - Activity log

---

## EFFECT TIERS

| Nominal (IDR) | Effect | Durasi |
|----------------|--------|--------|
| Rp1.000 - Rp9.999 | Sparkle (bintang kuning) | 5 detik |
| Rp10.000 - Rp49.999 | Fire (api merah) | 8 detik |
| Rp50.000 - Rp99.999 | Rainbow (pelangi) | 12 detik |
| Rp100.000 - Rp499.999 | Galaxy (ungu galaxy) | 15 detik |
| Rp500.000+ | Legendary (emas epic) | 20 detik |

---

## FLOW DIAGRAM

```
[Donatur] → [Saweria/Socialbuzz/BagiBagi]
                    ↓ (webhook)
         [Middleware Server (Node.js)]
                    ↓ (queue)
      [Roblox Server polls setiap 3 detik]
                    ↓
         [DonationHandler processes]
              ↓         ↓         ↓
         [Effects]  [Leaderboard]  [Notification]
              ↓         ↓              ↓
         [Player]  [DataStore]    [All Clients]
```

---

## TECH STACK

- **Game**: Roblox (Luau)
- **Middleware**: Node.js + Express
- **Dashboard**: Vanilla HTML/CSS/JS
- **Data**: Roblox DataStore (OrderedDataStore)
- **Platforms**: Saweria, Socialbuzz, Bagi-Bagi

---

## NOTES

- Roblox tidak support incoming HTTP request langsung, jadi perlu middleware sebagai "jembatan"
- Middleware menerima webhook → queue → Roblox poll setiap 3 detik
- Semua data leaderboard tersimpan di Roblox DataStore
- Daily leaderboard auto-reset setiap hari (00:00 server time)
- Effect bisa di-toggle ON/OFF via admin command atau config

---

## LICENSE

MIT License - Free to use and modify.
