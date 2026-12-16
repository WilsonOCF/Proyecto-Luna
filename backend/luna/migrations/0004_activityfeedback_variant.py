from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ('luna', '0003_content_steps'),
    ]

    operations = [
        migrations.AddField(
            model_name='activityfeedback',
            name='variant',
            field=models.CharField(blank=True, default='', max_length=40),
        ),
    ]
