# Luna — tu compañera que te recuerda

Proyecto del curso **Diseño de Interfaces de Usuario** (UNMSM). App de bienestar con una mascota, Luna, que recuerda lo que le cuentas, te sugiere actividades según tus gustos y te ayuda a hacer planes con personas que comparten tus intereses.

- `frontend/` — app Flutter (Android).
- `backend/` — Django REST + PostgreSQL/SQLite, IA con DeepSeek.
- `mockup/luna-mockup.html` — mockup interactivo del diseño.
- `LEEME.md` — **cómo levantar todo paso a paso** (backend, app, Spotify, variables).
- `PLAN-BACKEND.md` — plan y decisiones del backend.

## Archivos privados (no están en el repo)

Pídeselos al dueño del proyecto por privado:

| Archivo | Para qué |
|---|---|
| `backend/.env` | Claves de DeepSeek, YouTube, etc. Usa `backend/.env.example` como plantilla. |
| `frontend/android/app/google-services.json` | Configuración de Firebase (login). |
| `frontend/lib/firebase_options.dart` | Configuración de Firebase (login). |

Sin los dos de Firebase la app no compila. Nunca los subas al repositorio.

## Probar rápido

El backend ya está desplegado en Railway; para usar la app sin levantar nada, instala el APK que comparte el equipo.

## Colaborar

1. Crea una rama: `git checkout -b mi-cambio`.
2. Antes de subir: `flutter analyze lib` y `flutter test` en `frontend/`, y `python manage.py test` en `backend/`.
3. Abre un Pull Request hacia `main`.
