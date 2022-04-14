import django.db.models.deletion
from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("stage", "0002_ethnicity_personethnicity"),
    ]

    operations = [
        migrations.CreateModel(
            name="Iwi",
            fields=[
                (
                    "id",
                    models.BigAutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("code", models.CharField(max_length=255)),
                ("description", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "db_table": "iwi",
            },
        ),
        migrations.CreateModel(
            name="PersonIwi",
            fields=[
                (
                    "id",
                    models.BigAutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("rank", models.IntegerField()),
                ("lastchange", models.DateTimeField(blank=True, null=True)),
                ("who", models.CharField(blank=True, max_length=255, null=True)),
                (
                    "iwi",
                    models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, to="stage.iwi"),
                ),
                (
                    "person",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE, to="stage.person"
                    ),
                ),
            ],
            options={
                "db_table": "person_iwi",
            },
        ),
    ]
