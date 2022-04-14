import django.db.models.deletion
from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("stage", "0001_initial"),
    ]

    operations = [
        migrations.CreateModel(
            name="Ethnicity",
            fields=[
                (
                    "id",
                    models.BigAutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("code", models.CharField(max_length=255)),
                ("group", models.CharField(blank=True, max_length=50, null=True)),
            ],
            options={
                "db_table": "ethnicity",
                "managed": False,
            },
        ),
        migrations.CreateModel(
            name="PersonEthnicity",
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
                    "ethnicity",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE, to="stage.ethnicity"
                    ),
                ),
                (
                    "person",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE, to="stage.person"
                    ),
                ),
            ],
            options={
                "db_table": "person_ethnicity",
            },
        ),
    ]
