"""Catálogo curado, igual al mockup (mockup/luna-mockup.html).

Cada actividad pertenece a UNA necesidad y tiene una posición fija dentro de
ella. `asset` le dice a la app qué pantalla abrir:
  breathing, draw, chat, sounds, music, plans  (pantallas propias)
  ""  + url                                        (se abre fuera: YouTube)
Los enlaces de video son búsquedas de ejemplo: revisarlos antes de presentar.
"""

YT = "https://www.youtube.com/results?search_query="

# Sesiones guiadas (Luna las narra con la voz del teléfono).
GUIDED = {
    "escaneo-corporal": [
        ("Busca una posición cómoda, sentado o acostado. Cierra los ojos si quieres.", 15),
        ("Respira hondo por la nariz… y suelta el aire despacio por la boca.", 15),
        ("Lleva tu atención a los pies. Nota cómo se sienten, sin cambiar nada.", 25),
        ("Sube a las piernas y las rodillas. Si hay tensión, déjala ir al soltar el aire.", 25),
        ("Ahora la panza y el pecho. Siente cómo suben y bajan con cada respiración.", 25),
        ("Pasa a los hombros. Súbelos un poquito… y déjalos caer.", 20),
        ("Relaja los brazos, las manos y los dedos.", 20),
        ("Afloja la mandíbula, la frente y los ojos.", 20),
        ("Siente tu cuerpo completo, más ligero. Respira tranquilo unos segundos más.", 30),
        ("Muy bien. Cuando quieras, abre los ojos. Lo hiciste genial.", 10),
    ],
    "estiramientos": [
        ("Ponte de pie y sacude suavemente las manos y los brazos.", 20),
        ("Estira los brazos hacia arriba como si quisieras tocar el techo.", 25),
        ("Inclínate hacia la derecha con los brazos arriba… y ahora hacia la izquierda.", 30),
        ("Gira los hombros hacia atrás cinco veces, despacio.", 25),
        ("Lleva la oreja hacia el hombro derecho… y luego al izquierdo.", 30),
        ("Entrelaza las manos detrás de la espalda y abre el pecho.", 25),
        ("Dobla un poco las rodillas y deja caer el torso hacia adelante, relajado.", 30),
        ("Sube muy despacio, vértebra por vértebra. Respira hondo.", 25),
        ("¡Listo! Tu cuerpo te lo agradece.", 10),
    ],
    "caminata-corta": [
        ("Vamos a caminar unos minutos. Puede ser en tu casa, un pasillo o afuera.", 20),
        ("Camina a tu ritmo y fíjate en cómo tus pies tocan el suelo.", 60),
        ("Mira a tu alrededor y nombra en silencio tres colores que veas.", 60),
        ("Escucha: ¿qué sonidos hay cerca? ¿y lejos?", 60),
        ("Respira al ritmo de tus pasos: cuatro pasos inhalando, cuatro soltando el aire.", 90),
        ("Suelta los hombros y sigue caminando tranquilo.", 120),
        ("Ve bajando el ritmo poco a poco hasta detenerte.", 30),
        ("Bien hecho. Moverte un poco cambia el día.", 10),
    ],
}

CONTENT = [
    # slug, kind, title, subtitle, url, asset, illustration, min, needs, tags, position
    # Calmarme
    ("respiracion-478", "activity", "Respiración 4-7-8", "Luna te guía paso a paso", "", "breathing", "calm", 3, ["calm"], ["respirar"], 1),
    ("mezcla-lluvia-fogata", "sound", "Mezcla de lluvia y fogata", "Sonidos relajantes, sin internet", "", "sounds", "rain", 10, ["calm"], ["lluvia", "naturaleza"], 2),
    ("escaneo-corporal", "activity", "Escaneo corporal guiado", "Suelta la tensión del cuerpo", "", "guided", "stretch", 5, ["calm"], ["relajación"], 3),
    ("suelta-preocupacion", "activity", "Suelta lo que te preocupa", "Escríbeselo a Luna", "", "chat", "letter", 2, ["calm"], ["escribir"], 4),
    # Reírme
    ("dosis-risa", "video", "Dosis de risa: 3 videos", "Videos cortos de humor", YT + "videos+graciosos+cortos", "dose", "laugh", 8, ["laugh"], ["humor", "comedia"], 1),
    ("animales-graciosos", "video", "Animales haciendo cosas raras", "Para reír un rato", YT + "animales+graciosos", "", "dog", 4, ["laugh"], ["mascotas", "animales", "perros"], 2),
    ("standup-corto", "video", "Stand-up corto", "Humor en español", YT + "stand+up+comedy+espa%C3%B1ol+corto", "", "mask", 6, ["laugh"], ["humor", "comedia", "stand-up"], 3),
    # Distraerme
    ("dibujo-libre", "activity", "Dibujo libre", "Sin reglas, solo colores", "", "draw", "letter", 5, ["distract"], ["arte", "dibujar"], 1),
    ("juego-palabras", "activity", "Juego de palabras con Luna", "Un juego corto por chat", "", "chat", "chat", 3, ["distract"], ["juegos", "leer"], 2),
    # Dormir
    ("piano-dormir", "playlist", "Piano suave para dormir", "Spotify · se apaga solo", "", "music", "moon", 30, ["sleep"], ["música", "piano"], 1),
    ("historia-dormir", "activity", "Historia de Luna para dormir", "Narrada con calma", "", "story", "moon", 12, ["sleep"], ["leer", "historias"], 2),
    ("sonidos-dormir", "sound", "Sonidos para dormir", "Olas, lluvia o viento con temporizador", "", "sounds", "wave", 30, ["sleep"], ["mar", "naturaleza"], 3),
    ("respiracion-lenta", "activity", "Respiración lenta", "Para bajar el ritmo antes de dormir", "", "breathing", "calm", 3, ["sleep"], ["respirar"], 4),
    # Concentrarme
    ("lofi-estudiar", "playlist", "Lo-fi para estudiar", "Spotify · 25 min", "", "music", "focus", 25, ["focus"], ["lo-fi", "música", "estudiar"], 1),
    ("tu-musica", "playlist", "Tu música con Luna", "Tus playlists de Spotify", "", "music", "note", 20, ["focus"], ["música"], 2),
    ("estudiar-con-alguien", "activity", "Estudiar con alguien", "Busca o crea un plan de estudio", "", "plans", "book", 60, ["focus"], ["estudiar", "salir con amigos"], 3),
    # Soltar energía
    ("estiramientos", "activity", "Estiramientos", "5 minutos para soltar el cuerpo", "", "guided", "stretch", 5, ["energy"], ["deportes", "moverse"], 1),
    ("caminata-corta", "activity", "Caminata corta", "Luna te acompaña con audio", "", "guided", "dog", 15, ["energy"], ["mascotas", "salir"], 2),
]

# Categorías de humor para la "Dosis de risa". La IA solo elige claves de
# aquí (y puede proponer el título); la búsqueda de YouTube la arma el backend.
# key, subtítulo, ilustración (assets/kawaii), título por defecto, búsqueda
HUMOR = [
    ("animales", "Animales", "dog", "Perritos que no entienden las escaleras", "perritos graciosos escaleras"),
    ("standup", "Stand-up", "mask", "Un monólogo corto para reír", "stand up comedy español corto"),
    ("sketches", "Sketches", "popcorn", "Un sketch corto de comedia", "sketch comedia corto español"),
    ("absurdo", "Humor absurdo", "laugh", "Cuando intentas ser productivo a las 2 am", "humor absurdo corto"),
    ("scifi", "Sci-fi cómico", "alien", "Si los alienígenas fueran tus compañeros", "sketch comedia ciencia ficcion"),
    ("fails", "Fails", "ball", "Fails que nadie vio venir", "fails graciosos cortos"),
    ("bebes", "Bebés", "together", "Bebés que se ríen sin parar", "bebes riendo videos graciosos"),
    ("dibujos", "Dibujos animados", "dice", "Escenas de dibujos que dan risa", "escenas graciosas dibujos animados"),
    ("parodias", "Parodias musicales", "note", "Una canción famosa, en versión parodia", "parodia musical graciosa español"),
]
HUMOR_BY_KEY = {h[0]: h for h in HUMOR}


def dose_step(key, title=""):
    """Un video de la dosis en la forma que lee la app: {text, subtitle, illustration, url, category}."""
    from urllib.parse import quote_plus

    _, subtitle, illustration, default_title, query = HUMOR_BY_KEY[key]
    return {"text": title or default_title, "subtitle": subtitle, "illustration": illustration,
            "url": YT + quote_plus(query), "category": key}


# La "Dosis de risa" fija (si la IA no está disponible). El equipo puede
# cambiarla desde el admin (campo steps).
DOSE = [dose_step("absurdo"), dose_step("animales"), dose_step("scifi")]

# Antes existían y ya no van en ninguna necesidad del mockup.
RETIRED = ["olas-del-mar", "subir-animo", "sudoku"]  # sudoku: a los usuarios les estresaba

HELP_LINES = [
    # country, name, number, description, emergency, order  — VERIFICAR antes de publicar
    ("PE", "Línea 113, opción 5", "113", "Salud mental · gratuita · 24 horas", False, 1),
    ("PE", "SAMU", "106", "Emergencias médicas · si estás en peligro inmediato", True, 2),
]
