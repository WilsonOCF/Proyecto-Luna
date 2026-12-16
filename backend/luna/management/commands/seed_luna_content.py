from django.core.management.base import BaseCommand

from luna.catalog import CONTENT, DOSE, GUIDED, HELP_LINES, RETIRED
from luna.models import ContentItem, HelpLine


class Command(BaseCommand):
    help = "Carga o actualiza el catálogo (igual al mockup) y las líneas de ayuda."

    def handle(self, *args, **options):
        for slug, kind, title, subtitle, url, asset, ill, minutes, needs, tags, position in CONTENT:
            ContentItem.objects.update_or_create(slug=slug, defaults=dict(
                kind=kind, title=title, subtitle=subtitle, url=url, asset=asset, illustration=ill,
                duration_min=minutes, needs=needs, tags=tags, position=position, is_active=True,
                steps=DOSE if slug == "dosis-risa" else [{"text": t, "seconds": sec} for t, sec in GUIDED.get(slug, [])],
            ))
        ContentItem.objects.filter(slug__in=RETIRED).update(is_active=False)
        for country, name, number, desc, emergency, order in HELP_LINES:
            HelpLine.objects.update_or_create(country=country, number=number, defaults=dict(
                name=name, description=desc, is_emergency=emergency, order=order, is_active=True,
            ))
        self.stdout.write(self.style.SUCCESS(f"{len(CONTENT)} contenidos y {len(HELP_LINES)} líneas de ayuda listos."))
