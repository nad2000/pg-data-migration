import django.db.models.deletion
from django.db import migrations, models


class Migration(migrations.Migration):

    initial = True

    dependencies = []

    operations = [
        migrations.CreateModel(
            name="Person",
            fields=[
                (
                    "id",
                    models.BigAutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("person", models.CharField(max_length=7)),
                ("orc_id", models.CharField(blank=True, max_length=20, null=True)),
                ("activity", models.CharField(blank=True, max_length=2, null=True)),
                ("title", models.CharField(blank=True, max_length=35, null=True)),
                ("initials", models.CharField(blank=True, max_length=15, null=True)),
                ("firstname", models.CharField(blank=True, max_length=30, null=True)),
                ("lastname", models.CharField(blank=True, max_length=50, null=True)),
                ("salutation", models.CharField(blank=True, max_length=100, null=True)),
                ("friendlyname", models.CharField(blank=True, max_length=50, null=True)),
                ("labelname", models.CharField(blank=True, max_length=120, null=True)),
                ("source", models.CharField(blank=True, max_length=3, null=True)),
                ("position", models.CharField(blank=True, max_length=80, null=True)),
                ("address", models.TextField(blank=True, null=True)),
                ("delivery", models.TextField(blank=True, null=True)),
                ("pocode", models.CharField(blank=True, max_length=8, null=True)),
                ("city", models.CharField(blank=True, max_length=25, null=True)),
                ("country", models.CharField(blank=True, max_length=30, null=True)),
                ("phone", models.CharField(blank=True, max_length=20, null=True)),
                ("extension", models.CharField(blank=True, max_length=5, null=True)),
                ("fax", models.CharField(blank=True, max_length=20, null=True)),
                ("phonepvt", models.CharField(blank=True, max_length=20, null=True)),
                ("email", models.CharField(blank=True, max_length=50, null=True)),
                ("institution", models.CharField(blank=True, max_length=120, null=True)),
                ("department", models.CharField(blank=True, max_length=120, null=True)),
                ("active", models.BooleanField()),
                ("notation", models.TextField(blank=True, null=True)),
                ("publish", models.BooleanField()),
                ("rcccomment", models.TextField(blank=True, null=True)),
                ("gender", models.CharField(blank=True, max_length=1, null=True)),
                ("maoridescent", models.BooleanField()),
                ("yearhipd", models.IntegerField(blank=True, null=True)),
                ("yearhipdsince", models.IntegerField(blank=True, null=True)),
                ("marsdennewsletter", models.BooleanField()),
                ("yearadded", models.IntegerField(blank=True, null=True)),
                ("usewhen", models.CharField(blank=True, max_length=20, null=True)),
                ("url", models.CharField(blank=True, max_length=150, null=True)),
                ("date_added", models.DateTimeField(blank=True, null=True)),
                ("date_changed", models.DateTimeField(blank=True, null=True)),
                ("ref_update_request", models.BooleanField(db_column="ref update request")),
                (
                    "date_update_request",
                    models.DateTimeField(blank=True, db_column="date update request", null=True),
                ),
            ],
            options={
                "db_table": "person",
                "managed": False,
            },
        ),
        migrations.CreateModel(
            name="Rcc",
            fields=[
                (
                    "id",
                    models.BigAutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("rcc", models.CharField(max_length=7)),
                ("description", models.CharField(blank=True, max_length=80, null=True)),
                ("source", models.CharField(blank=True, max_length=255, null=True)),
                ("code", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "db_table": "rcc_master",
                "managed": False,
            },
        ),
        migrations.CreateModel(
            name="PersonRcc",
            fields=[
                (
                    "id",
                    models.BigAutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "person",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE, to="stage.person"
                    ),
                ),
                (
                    "rcc",
                    models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, to="stage.rcc"),
                ),
            ],
            options={
                "db_table": "person_rcc",
            },
        ),
    ]
