# API Integrations

LifeOS integrates with external APIs to enrich tracking data. All integrations are optional and the app functions fully offline without them.

---

## OpenFoodFacts

**Purpose:** Nutrition data lookup by barcode scan or text search.

**Service location:** `lib/shared/nutrition/`

**Base URL:** `https://world.openfoodfacts.org/api/v2/`

### Endpoints Used

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/product/{barcode}.json` | GET | Get product by barcode |
| `/cgi/search.pl` | GET | Search products by name |

### Data Retrieved
- Product name and brand
- Nutri-Score grade
- Calories (kcal per 100g and per serving)
- Macronutrients: protein, carbohydrates, fat, fiber
- Serving size

### Configuration
No API key required. OpenFoodFacts is a free, open database.

### Rate Limiting
- Respect the User-Agent header requirement (include app name and version)
- Maximum 100 requests per minute recommended

### Error Handling
- Network failure: fall back to manual nutrition entry
- Product not found: prompt user for manual entry
- Cache successful lookups locally in Drift

---

## OpenWeatherMap

**Purpose:** Weather context for correlation analysis (mood vs. weather, energy vs. temperature).

**Service location:** `lib/features/integrations/`

**Base URL:** `https://api.openweathermap.org/data/3.0/`

### Endpoints Used

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/onecall` | GET | Current weather + 7-day forecast |

### Query Parameters
- `lat`, `lon` — Device location coordinates
- `appid` — API key (stored via envied, obfuscated)
- `units` — `metric`
- `exclude` — `minutely,alerts`

### Data Retrieved
- Temperature (current, feels-like, min, max)
- Humidity percentage
- Weather condition (clear, clouds, rain, snow, etc.)
- UV index
- Sunrise and sunset times

### Configuration
Requires a free-tier API key from [openweathermap.org](https://openweathermap.org/api).

Store the key in `.env`:
```
OPENWEATHER_API_KEY=your_key_here
```

### Rate Limiting
- Free tier: 1,000 calls/day
- App fetches weather once per hour maximum and caches locally

### Error Handling
- Missing API key: skip weather integration silently
- Network failure: use last cached weather data
- Invalid coordinates: skip weather fetch

---

## Spotify Web API

**Purpose:** Music listening context for mood and focus correlation.

**Service location:** `lib/features/integrations/`

**Base URL:** `https://api.spotify.com/v1/`

### Endpoints Used

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/me/player/recently-played` | GET | Recently played tracks |
| `/me/player/currently-playing` | GET | Currently playing track |
| `/audio-features/{id}` | GET | Track audio features (energy, valence, tempo) |

### Authentication
OAuth 2.0 PKCE flow (no client secret on device).

Required scopes:
- `user-read-recently-played`
- `user-read-currently-playing`

### Data Retrieved
- Track name, artist, album
- Audio features: energy, valence (happiness), tempo, danceability
- Listening timestamp and duration

### Configuration
Requires Spotify Developer credentials.

Store in `.env`:
```
SPOTIFY_CLIENT_ID=your_client_id_here
SPOTIFY_REDIRECT_URI=lifeos://spotify-callback
```

### Rate Limiting
- Standard rate limit: ~180 requests per minute
- App polls every 5 minutes when active, caches results locally

### Error Handling
- User not authenticated: show connect prompt in settings
- Token expired: refresh automatically via PKCE flow
- Network failure: use last cached listening data
- No active playback: skip silently

---

## General Integration Principles

1. **All integrations are optional** — the app must work fully offline
2. **API keys use envied** with obfuscation, never hardcoded
3. **Cache aggressively** — store API responses in Drift for offline access
4. **Fail silently** — never show error dialogs for optional integrations
5. **Respect rate limits** — implement local throttling and caching
6. **HTTPS only** — no HTTP endpoints permitted
