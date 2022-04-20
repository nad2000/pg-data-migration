import django.db.models.deletion
import model_utils.fields
import taggit.managers
from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("taggit", "0004_alter_taggeditem_content_type_alter_taggeditem_tag"),
        ("stage", "0003_iwi_personiwi"),
    ]

    operations = [
        migrations.CreateModel(
            name="Fund",
            fields=[
                (
                    "id",
                    models.BigAutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("code", models.CharField(blank=True, max_length=2, null=True, unique=True)),
                ("code3", models.CharField(blank=True, max_length=255, null=True)),
                ("description", models.CharField(blank=True, max_length=255, null=True)),
                ("cost_centre", models.IntegerField(blank=True, null=True)),
                ("catalyst_cost_centre", models.IntegerField(blank=True, null=True)),
            ],
            options={
                "db_table": "fund",
            },
        ),
        migrations.CreateModel(
            name="Panel",
            fields=[
                (
                    "id",
                    models.BigAutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "state",
                    model_utils.fields.StatusField(
                        choices=[
                            ("new", "new"),
                            ("draft", "draft"),
                            ("preliminary", "preliminary"),
                            ("active", "active"),
                            ("archived", "archived"),
                        ],
                        default="new",
                        max_length=100,
                        no_check_for_status=True,
                    ),
                ),
                ("code", models.CharField(blank=True, max_length=3, null=True)),
                ("description", models.CharField(blank=True, max_length=255, null=True)),
                ("active", models.BooleanField()),
                (
                    "fund",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.fund",
                    ),
                ),
            ],
            options={
                "db_table": "panel",
            },
        ),
        migrations.CreateModel(
            name="Proposal",
            fields=[
                (
                    "state",
                    model_utils.fields.StatusField(
                        choices=[
                            ("new", "new"),
                            ("draft", "draft"),
                            ("preliminary", "preliminary"),
                            ("submitted", "submitted"),
                        ],
                        default="new",
                        max_length=100,
                        no_check_for_status=True,
                    ),
                ),
                ("number", models.CharField(max_length=10, primary_key=True, serialize=False)),
                ("project", models.TextField(blank=True, null=True)),
                (
                    "decision",
                    model_utils.fields.StatusField(
                        blank=True,
                        choices=[
                            ("MFC", "MFC"),
                            ("EIS", "EIS"),
                            ("HUM", "HUM"),
                            ("MIS", "MIS"),
                            ("No", "No"),
                            ("PSE", "PSE"),
                            ("SOC", "SOC"),
                            ("ESA", "ESA"),
                            ("EHB", "EHB"),
                            ("BMS", "BMS"),
                            ("B&B", "B&B"),
                            ("EEB", "EEB"),
                            ("PCB", "PCB"),
                            ("CMP", "CMP"),
                            ("LFS", "LFS"),
                        ],
                        default="MFC",
                        max_length=100,
                        no_check_for_status=True,
                        null=True,
                    ),
                ),
                ("active", models.BooleanField()),
                (
                    "funds_requested",
                    models.DecimalField(blank=True, decimal_places=2, max_digits=15, null=True),
                ),
                ("notation", models.TextField(blank=True, null=True)),
                ("rcc", models.FloatField(blank=True, null=True)),
                ("category", models.CharField(blank=True, max_length=2, null=True)),
                ("summary", models.TextField(blank=True, null=True)),
                ("abstract", models.TextField(blank=True, null=True)),
                ("quartile", models.CharField(blank=True, max_length=50, null=True)),
                (
                    "coordinator",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="coordinator_for",
                        to="stage.person",
                    ),
                ),
                (
                    "fund",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.fund",
                    ),
                ),
                (
                    "keywords",
                    taggit.managers.TaggableManager(
                        help_text="A comma-separated list of tags.",
                        through="taggit.TaggedItem",
                        to="taggit.Tag",
                        verbose_name="Tags",
                    ),
                ),
                (
                    "panels",
                    models.ManyToManyField(
                        blank=True, db_table="panel_proposal", to="stage.Panel"
                    ),
                ),
                (
                    "principal",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="principal_for",
                        to="stage.person",
                    ),
                ),
            ],
            options={
                "db_table": "proposal",
            },
        ),
    ]
