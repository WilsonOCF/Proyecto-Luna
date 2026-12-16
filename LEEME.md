# Luna — tu compañera que te recuerda (proyecto DIU)

Basado en Lueur (frontend Flutter + backend Django). Esta carpeta tiene todo lo necesario para levantar ambos.

- `frontend/` — app Flutter (Android). Apunta por defecto al backend local `http://10.0.2.2:8000`.
- `backend/` — Django REST + SQLite. App nueva `luna/` (memoria, seguimientos, actividades, planes, ayuda).
- `mockup/luna-mockup.html` — mockup interactivo del diseño.
- `PLAN-BACKEND.md` — plan y estado del backend.

## Backend

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\python -m pip install -r requirements.txt
copy .env.example .env          # y completa las claves (abajo)
.\.venv\Scripts\python manage.py migrate
.\.venv\Scripts\python manage.py collectstatic --noinput
.\.venv\Scripts\python manage.py seed_luna_content   # catálogo de actividades y líneas de ayuda
.\.venv\Scripts\python manage.py runserver 0.0.0.0:8000
```

Variables de `backend/.env` (nunca subirlas a Git):

| Variable | Para qué |
|---|---|
| `LLM_API_KEY`, `LLM_BASE_URL`, `LLM_MODEL` | Modelo de IA (DeepSeek: `https://api.deepseek.com/v1/chat/completions`, `deepseek-chat`) |
| `FIREBASE_PROJECT_ID` | Verificar el login sin cuenta de servicio (`lueur-app-d6c35`) |
| `FIREBASE_CREDENTIALS_PATH` | Opcional: JSON de cuenta de servicio. Activa notificaciones push y la verificación de tokens revocados |
| `LLM_LIMIT_RPM`, `LLM_LIMIT_TPM`, `LLM_READ_TIMEOUT` | Límites y tiempo de espera de la IA |
| `YOUTUBE_API_KEY` | Opcional: clave de YouTube Data API v3. La "Dosis de risa" muestra videos reales (título, miniatura, enlace directo); sin ella usa búsquedas de YouTube |

Tests: `.\.venv\Scripts\python manage.py test` (270 tests).

Notificaciones de seguimiento (cron cada 15 min en producción): `python manage.py send_followups`.

## Frontend

```powershell
cd frontend
flutter pub get
flutter run -d emulator-5554 --dart-define=APP_ENV=development --android-skip-build-dependency-validation
```

Para usar otro backend: `--dart-define=API_BASE_URL=https://...`

## Spotify (música con Luna)

La app usa la Web API de Spotify con login PKCE (sin secreto en la app). Hay que crear la app en Spotify una vez:

1. Entra a https://developer.spotify.com/dashboard con tu cuenta y pulsa **Create app**.
2. Nombre: `Luna DIU`. **Redirect URI**: `luna-diu://spotify-callback` (exacto). APIs: marca **Web API**.
3. Copia el **Client ID**.
4. En **User Management** añade el correo de cada cuenta de Spotify que vaya a probar (máx. 5 en modo desarrollo).
5. Ejecuta la app con el Client ID:

```powershell
flutter run -d emulator-5554 --dart-define=APP_ENV=development --dart-define=SPOTIFY_CLIENT_ID=TU_CLIENT_ID --android-skip-build-dependency-validation
```

Notas: para reproducir/pausar/siguiente desde Luna Spotify exige **Premium** y la app de Spotify abierta en el teléfono (si no hay dispositivo activo, Luna ofrece "Abrir Spotify"). Sin Premium se pueden ver playlists y abrirlas.

## Qué hay nuevo (Luna 2.0)

- **Memoria real**: tras cada mensaje, la IA extrae recuerdos (eventos con fecha, gustos, personas, preocupaciones, hábitos). Luna los usa en el chat y se ven/corrigen/borran en Perfil › Lo que Luna recuerda. Los sensibles se confirman antes de usarse.
- **Seguimientos**: un evento ("examen el jueves") genera una pregunta para el día siguiente ("¿Cómo te fue en el examen?") en Inicio.
- **Conocer a Luna**: onboarding conversacional la primera vez (nombre, qué te estresa, qué te gusta, hora de mensajes).
- **Actividades** (pestaña nueva): por necesidad (calmarme, reírme, dormir…), con sugerencias explicadas y antes/después que enseña a Luna qué te funciona. "Lo que te funciona" aparece en el Diario.
- **Planes** (pestaña nueva): crear, apuntarse, chat grupal, reportar y bloquear. Solo con cuenta y en lugares públicos.
- **Ayuda ahora**: botón en Inicio y Perfil, líneas de Perú (verificar), persona de confianza, respiración y 5-4-3-2-1. Detección de crisis en español.
- **Voz**: micrófono en el chat (dictado) y botón para que Luna lea sus respuestas.
- **Español en el backend** y **DeepSeek** como proveedor de IA.

## Pendiente / límites conocidos

- Notificaciones push reales: requieren el JSON de cuenta de servicio de Firebase y registrar el token del dispositivo (`firebase_messaging` en la app).
- Mezclador de sonidos propio: por ahora los sonidos abren YouTube.
- Textos nuevos solo en español (falta traducir al inglés).
- Verificar los números de las líneas de ayuda antes de publicar.
