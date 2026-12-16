# Plan del backend — Luna (tu compañera que te recuerda)

Basado en el código actual de `lueur-diu/backend` (Django + DRF) y en el mockup `mockup/luna-mockup.html`.

## Punto de partida (lo que ya existe)

| Pieza | Dónde | Estado |
|---|---|---|
| Chat con Luna (IA) | `therapist/views.py` → `GenerateResponseAPIView`, `therapist/ai_model.py` | Funciona con Groq (`openai/gpt-oss-20b`), formato OpenAI |
| Memoria básica | `User.memory_summary` (≤600 caracteres), `_update_user_memory()` | Un solo resumen de texto que se reescribe al cerrar sesión (`[SESSION_END]`). Sin recuerdos separados, sin fechas, sin poder verlos o editarlos |
| Detección de crisis | `therapist/crisis.py`, `crisis_ar.py` | **Solo inglés y árabe.** La respuesta da el 988 (EE. UU.) |
| Idiomas | `accounts.PreferredLanguage`, `luna_prompts.py` | **Solo `en` y `ar`.** El frontend ya está en español |
| Límite de gasto de IA | `therapist/groq_budget_guard.py` | Ajustado a los límites de Groq |
| Diario, actividades, carta semanal, reportes | `therapist/models.py` (`JournalEntry`, `ContentReport`) | Funciona |
| Login | Firebase ID token → `core/firebase_auth.py` | Requiere la credencial de Firebase Admin |

---

## Sprint 0 — Requisitos previos (lo primero, es corto)

### 0.1 Credenciales (`backend/.env`, nunca en el repo ni en el chat)
- `LLM_API_KEY` — clave del modelo (DeepSeek o Groq).
- `FIREBASE_CREDENTIALS_PATH` — JSON de cuenta de servicio de Firebase (**obligatorio** para que el login funcione contra el backend local; también sirve después para las notificaciones push).

### 0.2 Proveedor de IA configurable
Hoy la URL, el modelo y la clave de Groq están fijos en `ai_model.py`. Pasarlos a variables:

```
LLM_BASE_URL=https://api.deepseek.com/v1/chat/completions   # o https://api.groq.com/openai/v1/chat/completions
LLM_MODEL=deepseek-chat                                      # o openai/gpt-oss-20b
LLM_API_KEY=...
```
- Quitar los parámetros propios de gpt-oss (`reasoning_effort`) cuando el proveedor no es Groq.
- Ajustar `groq_budget_guard.py` (renombrar a `llm_budget_guard`) con límites configurables por variable.

### 0.3 Español en el backend (crítico)
- `PreferredLanguage`: añadir `es` (+ migración) y que sea el valor por defecto.
- `luna_prompts.py`: prompt del sistema, resumen de memoria, carta semanal, mensajes de error y de crisis **en español**.
- `crisis_es.py`: palabras y frases de riesgo en español ("no quiero vivir", "quiero morir", "suicidarme", "matarme", "hacerme daño", "no aguanto más", etc.), con normalización de tildes. Hay que correr los tres detectores (es, en, ar) siempre.
- Respuesta de crisis con números de **Perú**: Línea 113 opción 5 (salud mental, MINSA) y SAMU 106. **Verificar antes de publicar.**
- Tests: casos en español para crisis y para el idioma de respuesta.

---

## Sprint 1 — Memoria real de Luna

### Modelos nuevos (`therapist/models.py` o app nueva `memory`)

```python
class MemoryKind(TextChoices):
    EVENT = "event"          # examen el jueves
    LIKE = "like"            # le gusta la ciencia ficción
    PERSON = "person"        # su perro se llama Toby
    WORRY = "worry"          # le estresa exponer
    HABIT = "habit"          # estudia con lo-fi
    FACT = "fact"            # otros datos

class Memory(Model):
    user = FK(User, on_delete=CASCADE)
    kind = CharField(choices=MemoryKind)
    text = CharField(max_length=200)        # "Examen de cálculo"
    event_date = DateField(null=True)       # solo para EVENT
    importance = SmallIntegerField(1..5)
    sensitive = BooleanField(default=False) # salud, familia, etc.
    confirmed = BooleanField(default=True)  # sensibles empiezan en False
    source_entry = FK(JournalEntry, null=True, on_delete=SET_NULL)
    last_used_at = DateTimeField(null=True)
    created_at / updated_at

class FollowUp(Model):
    user = FK(User)
    memory = FK(Memory, on_delete=CASCADE)
    due_at = DateTimeField()
    status = pending | shown | answered | cancelled
    question = CharField(max_length=200)    # "¿Cómo te fue en el examen de cálculo?"
```

Campos nuevos en `User`: `learning_enabled` (bool), `checkin_hour`, `quiet_start`, `quiet_end`, `timezone` (por defecto `America/Lima`), `onboarding_done`, `trusted_contact_name`, `trusted_contact_phone`.

### Extracción de recuerdos
- Reusar el disparador actual (`trigger_memory_update`, al cerrar sesión).
- Nuevo prompt: la IA devuelve **JSON** con una lista de `{kind, text, event_date, importance, sensitive}`. Validar el JSON y descartar lo que no cumpla el formato.
- Pasarle también los recuerdos existentes para que diga "actualizar #12" en vez de duplicar.
- `sensitive=True` → `confirmed=False`; la app pregunta "¿Quieres que lo recuerde?".
- Si `learning_enabled=False`, no se extrae nada.
- Mantener `memory_summary` como un perfil corto de 2–3 frases.

### Uso de recuerdos en el chat
En `generate_ai_response`, elegir ~12 recuerdos confirmados:
1. eventos de los próximos 7 días o de los últimos 2;
2. los de mayor `importance`;
3. los que comparten palabras con el mensaje actual;
4. los más recientes.

Inyectarlos al prompt como lista, con la instrucción de usarlos con naturalidad y **no inventar nada que no esté en la lista**. Actualizar `last_used_at`.

### Seguimientos
- Al guardar un recuerdo `EVENT` con fecha → crear `FollowUp` para el día siguiente a la `checkin_hour`.
- `GET /api/v1/companion/followups/today/` → tarjeta "Luna se acordó" en Inicio.
- `POST /api/v1/companion/followups/{id}/answer/` → guarda la respuesta como entrada del diario.

### Endpoints de memoria
| Método | Ruta | Uso |
|---|---|---|
| GET | `/api/v1/memory/` | Lista "Lo que Luna recuerda" |
| PATCH | `/api/v1/memory/{id}/` | Corregir un recuerdo |
| POST | `/api/v1/memory/{id}/confirm/` | Confirmar un recuerdo sensible |
| DELETE | `/api/v1/memory/{id}/` | Olvidar uno |
| DELETE | `/api/v1/memory/` | Olvidar todo |
| PATCH | `/api/v1/accounts/me/` | `learning_enabled`, hora de mensajes, persona de confianza |

### Onboarding
`POST /api/v1/onboarding/` con `{name, stressors[], likes[], checkin_time}` → crea los recuerdos iniciales y marca `onboarding_done`.

---

## Sprint 2 — Notificaciones y ayuda

- Modelo `DeviceToken(user, token, platform, updated_at)` + `POST /api/v1/devices/`.
- Comando `send_followups` (cron cada 15 min en Railway): busca `FollowUp` vencidos y los envía con **Firebase Cloud Messaging** (`firebase_admin.messaging`, misma credencial de Firebase). Reglas: máximo 1 al día, respetar horas de silencio y zona horaria.
- `GET /api/v1/help-lines/?country=PE` → líneas de ayuda configurables desde el admin (no fijas en el código).

---

## Sprint 3 — Actividades y recomendaciones

### Modelos
```python
class ContentItem(Model):        # catálogo curado por el equipo (desde el admin)
    kind = video | sound | playlist | activity
    title, url_or_asset, duration_min
    needs = JSONField   # ["calm", "laugh", "sleep", "focus", "energy", "distract"]
    tags = JSONField    # ["humor absurdo", "animales", "lo-fi"]
    is_active

class ActivityFeedback(Model):
    user, item (FK ContentItem, null) , activity_type
    mood_before (1..5), mood_after (1..5), liked (null/True/False)
    created_at
```
- Ampliar `EntryType` con `sound`, `music`, `video`, `stretch`, etc.

### Recomendador (simple y explicable, sin IA para elegir)
Puntaje = coincide con la necesidad + coincide con gustos (recuerdos `LIKE`) + **efectividad personal** (% de veces que `mood_after > mood_before`) + algo de novedad − lo mostrado recientemente − lo marcado "no me recomiendes".
La IA solo escribe **el porqué** en una frase ("Sé que fue un día pesado y te gusta el humor absurdo"), o se usa una plantilla si no hay presupuesto.

### Endpoints
- `GET /api/v1/recommendations/?need=calm&limit=3`
- `POST /api/v1/activity-feedback/` (antes/después, 👍/👎, "no me recomiendes esto")
- `GET /api/v1/insights/what-works/` → barras de "Lo que te funciona" en el Diario.

---

## Sprint 4 — Planes y Spotify

### Planes
- `Plan(owner, kind, title, place, starts_at, capacity, description, status)`, `PlanMember`, `PlanMessage` (chat grupal que se cierra 24 h después), `PlanReport`, `UserBlock`.
- Verificación por correo universitario (`@unmsm.edu.pe`) → `User.verified_university`.
- Moderación: revisar título y descripción con la IA antes de publicar; los reportes llegan al admin.
- Recordatorio del plan con FCM y seguimiento al día siguiente ("¿Cómo te fue en el cine?") reutilizando `FollowUp`.

### Spotify
- Login con Spotify y reproducción en el **dispositivo** (`spotify_sdk`); el backend no guarda tokens de Spotify.
- El backend solo aporta la recomendación (playlists del catálogo `ContentItem`) y guarda el antes/después.
- Requiere Spotify Premium; en modo desarrollo hay un máximo de 5 usuarios registrados.

---

## Qué hace falta (credenciales)

| Qué | Para qué | Cuándo |
|---|---|---|
| Clave de IA (DeepSeek o Groq) | Luna, memoria, recomendaciones | Sprint 0 |
| JSON de Firebase Admin | Login + notificaciones push | Sprint 0 |
| Spotify Client ID + cuenta Premium | Música | Sprint 4 |
| Nada más | Voz (en el teléfono), YouTube (enlaces curados), sonidos (archivos propios) | — |

## Riesgos
- **Privacidad:** son datos emocionales. Si se usa DeepSeek, los mensajes se procesan en servidores de DeepSeek (China); decirlo en la política de privacidad o usar Groq.
- **Recuerdos equivocados:** por eso se pueden ver, corregir y confirmar.
- **Costo:** la extracción es una llamada extra por sesión; mantener el límite de gasto.
- **Tests:** el backend ya tiene muchos tests (`therapist/tests.py`, `accounts/tests.py`); cada sprint debe mantenerlos pasando y añadir los suyos.
