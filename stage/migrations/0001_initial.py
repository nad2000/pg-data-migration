import django.core.validators
import django.db.models.deletion
import django_fsm
import model_utils.fields
import simple_history.models
import taggit.managers
from django.conf import settings
from django.db import migrations, models

import stage.models


class Migration(migrations.Migration):

    initial = True

    dependencies = [
        ("contenttypes", "0002_remove_content_type_name"),
        migrations.swappable_dependency(settings.AUTH_USER_MODEL),
    ]

    operations = [
        migrations.CreateModel(
            name="SourceRor",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("notes", models.TextField(blank=True, null=True)),
            ],
            options={
                "db_table": "source_ror",
                "managed": False,
            },
        ),
        migrations.CreateModel(
            name="Affiliation",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("person_code", models.CharField(blank=True, max_length=8, null=True)),
                ("institution", models.CharField(blank=True, max_length=255, null=True)),
                (
                    "role",
                    models.CharField(
                        blank=True, max_length=200, null=True, verbose_name="Position/Job Title"
                    ),
                ),
                ("start_date", models.DateField(blank=True, null=True)),
                ("end_date", models.DateField(blank=True, null=True)),
                ("department", models.CharField(blank=True, max_length=100, null=True)),
            ],
            options={
                "db_table": "affiliation",
            },
        ),
        migrations.CreateModel(
            name="Award",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "name",
                    models.CharField(max_length=100, verbose_name="prestigious prize or medal"),
                ),
            ],
            options={
                "db_table": "award",
            },
        ),
        migrations.CreateModel(
            name="CareerStage",
            fields=[
                ("code", models.CharField(max_length=2, primary_key=True, serialize=False)),
                ("description", models.CharField(max_length=40)),
                ("definition", models.TextField(max_length=1000)),
            ],
            options={
                "db_table": "career_stage",
                "ordering": ["code"],
            },
        ),
        migrations.CreateModel(
            name="Category",
            fields=[
                (
                    "code",
                    stage.models.FixedCharField(max_length=3, primary_key=True, serialize=False),
                ),
                ("description", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "verbose_name_plural": "categories",
                "db_table": "category",
            },
        ),
        migrations.CreateModel(
            name="Contract",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("number", models.CharField(max_length=40, unique=True)),
                (
                    "refcode",
                    models.CharField(
                        blank=True, help_text="IE-Contracts REFCODE", max_length=40, null=True
                    ),
                ),
                ("year", models.CharField(blank=True, max_length=4, null=True)),
                ("source_code", models.CharField(blank=True, max_length=255, null=True)),
                ("proposal_number", models.CharField(blank=True, max_length=40, null=True)),
                ("principal_code", models.CharField(blank=True, max_length=8, null=True)),
                ("coordinator_code", models.CharField(blank=True, max_length=8, null=True)),
                ("supervisor_code", models.CharField(blank=True, max_length=255, null=True)),
                ("project_title", models.CharField(blank=True, max_length=500, null=True)),
                (
                    "mf_round_yr",
                    models.CharField(
                        blank=True, help_text="MF Funding Round Start", max_length=4, null=True
                    ),
                ),
                ("start_date", models.DateField(blank=True, null=True)),
                ("end_date", models.DateField(blank=True, null=True)),
                ("duration", models.IntegerField(blank=True, null=True)),
                ("notes", models.TextField(blank=True, null=True)),
                ("completed_on", models.DateField(blank=True, null=True)),
                ("seo_list", models.CharField(blank=True, max_length=255, null=True)),
                ("category", models.CharField(blank=True, max_length=2, null=True)),
                ("keyword_list", models.CharField(blank=True, max_length=255, null=True)),
                ("seo_keyword_list", models.CharField(blank=True, max_length=800, null=True)),
                ("fund_code", models.CharField(blank=True, max_length=4, null=True)),
                ("abstract", models.TextField(blank=True, null=True)),
                ("url", models.CharField(blank=True, max_length=120, null=True)),
                ("fin_received", models.BooleanField(blank=True, null=True)),
                ("fin_supp", models.BooleanField(blank=True, null=True)),
                ("code", models.CharField(blank=True, max_length=3, null=True)),
                ("panel_code", models.CharField(blank=True, max_length=3, null=True)),
                ("total_amount", models.IntegerField(blank=True, null=True)),
                ("actual_amount", models.IntegerField(blank=True, null=True)),
                ("currency", models.IntegerField(blank=True, null=True)),
            ],
            options={
                "db_table": "contract",
            },
            bases=(stage.models.ContractMixin, models.Model),
        ),
        migrations.CreateModel(
            name="ContractStatus",
            fields=[
                (
                    "code",
                    stage.models.FixedCharField(max_length=3, primary_key=True, serialize=False),
                ),
                ("description", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "verbose_name_plural": "contract statuses",
                "db_table": "contract_status",
            },
        ),
        migrations.CreateModel(
            name="CoordinatorRole",
            fields=[
                (
                    "code",
                    stage.models.FixedCharField(max_length=3, primary_key=True, serialize=False),
                ),
                ("description", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "db_table": "coordinator_role",
            },
        ),
        migrations.CreateModel(
            name="Country",
            fields=[
                (
                    "code",
                    stage.models.FixedCharField(max_length=2, primary_key=True, serialize=False),
                ),
                ("code3", stage.models.FixedCharField(max_length=3, unique=True)),
                ("name", models.CharField(blank=True, max_length=255, null=True)),
                ("num", models.FloatField(blank=True, null=True)),
                ("itu", models.CharField(blank=True, max_length=255, null=True)),
                ("fips", models.CharField(blank=True, max_length=255, null=True)),
                ("ioc", models.CharField(blank=True, max_length=255, null=True)),
                ("fifa", models.CharField(blank=True, max_length=255, null=True)),
                ("ds", models.CharField(blank=True, max_length=255, null=True)),
                ("wmo", models.CharField(blank=True, max_length=255, null=True)),
                ("gaul", models.FloatField(blank=True, null=True)),
                ("marc", models.CharField(blank=True, max_length=255, null=True)),
                ("dial", models.CharField(blank=True, max_length=255, null=True)),
                ("independent", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "verbose_name_plural": "countries",
                "db_table": "country",
            },
        ),
        migrations.CreateModel(
            name="Ethnicity",
            fields=[
                (
                    "code",
                    stage.models.FixedCharField(max_length=2, primary_key=True, serialize=False),
                ),
                ("group", models.CharField(blank=True, max_length=50, null=True)),
            ],
            options={
                "verbose_name_plural": "ethnicities",
                "db_table": "ethnicity",
            },
        ),
        migrations.CreateModel(
            name="EventType",
            fields=[
                (
                    "code",
                    stage.models.FixedCharField(max_length=3, primary_key=True, serialize=False),
                ),
                ("description", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "db_table": "event_type",
            },
        ),
        migrations.CreateModel(
            name="FieldOfResearch",
            fields=[
                (
                    "code",
                    models.CharField(
                        max_length=6, primary_key=True, serialize=False, verbose_name="field"
                    ),
                ),
                ("version", models.CharField(blank=True, max_length=10, null=True)),
                ("description", models.CharField(blank=True, max_length=120, null=True)),
                ("definition", models.CharField(blank=True, max_length=200, null=True)),
                ("division", models.CharField(max_length=4)),
                ("division_description", models.CharField(blank=True, max_length=60, null=True)),
                ("group", models.CharField(max_length=2)),
                ("group_description", models.CharField(blank=True, max_length=60, null=True)),
                (
                    "rcc_code",
                    models.CharField(blank=True, db_column="rcc", max_length=8, null=True),
                ),
                ("source", models.CharField(blank=True, max_length=255, null=True)),
                ("is_active", models.BooleanField(default=True)),
            ],
            options={
                "verbose_name_plural": "fields of research",
                "db_table": "field_of_research",
            },
        ),
        migrations.CreateModel(
            name="FieldOfStudy",
            fields=[
                (
                    "code",
                    stage.models.FixedCharField(
                        max_length=6, primary_key=True, serialize=False, verbose_name="code"
                    ),
                ),
                ("description", models.CharField(max_length=100, verbose_name="description")),
                ("division", stage.models.FixedCharField(max_length=4)),
                ("division_description", models.CharField(max_length=100)),
                ("group", stage.models.FixedCharField(max_length=2)),
                ("group_description", models.CharField(max_length=100)),
                ("definition", models.CharField(blank=True, max_length=200, null=True)),
                ("source", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "verbose_name_plural": "fields of study",
                "db_table": "field_of_study",
                "ordering": ["description"],
            },
        ),
        migrations.CreateModel(
            name="Fund",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "code",
                    stage.models.FixedCharField(blank=True, max_length=2, null=True, unique=True),
                ),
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
            name="Iwi",
            fields=[
                (
                    "id",
                    models.AutoField(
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
            name="Keyword",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("name", models.CharField(max_length=100, unique=True, verbose_name="name")),
                ("slug", models.SlugField(max_length=100, unique=True, verbose_name="slug")),
            ],
            options={
                "verbose_name": "Keyword",
                "verbose_name_plural": "Keywords",
                "db_table": "keyword",
            },
        ),
        migrations.CreateModel(
            name="KeywordedItem",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("object_id", models.IntegerField(db_index=True, verbose_name="object ID")),
                (
                    "content_type",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="%(app_label)s_%(class)s_tagged_items",
                        to="contenttypes.contenttype",
                        verbose_name="content type",
                    ),
                ),
                (
                    "tag",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="%(app_label)s_%(class)s_items",
                        to="stage.keyword",
                    ),
                ),
            ],
            options={
                "verbose_name": "keyworded item",
                "verbose_name_plural": "keyworded items",
                "db_table": "keyworded_item",
            },
        ),
        migrations.CreateModel(
            name="Panel",
            fields=[
                (
                    "id",
                    models.AutoField(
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
            name="Person",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("code", models.CharField(max_length=8, unique=True)),
                ("orcid", models.CharField(blank=True, max_length=20, null=True)),
                (
                    "activity",
                    models.CharField(
                        blank=True,
                        choices=[
                            ("CE", "CE"),
                            ("CO", "CO"),
                            ("CP", "CP"),
                            ("CU", "CU"),
                            ("CW", "CW"),
                        ],
                        max_length=2,
                        null=True,
                    ),
                ),
                (
                    "title",
                    models.CharField(
                        blank=True,
                        choices=[
                            ("Adjunct Professor", "Adjunct Professor"),
                            ("Assistant Professor", "Assistant Professor"),
                            ("Associate Professor", "Associate Professor"),
                            ("Assoc Professor", "Assoc Professor"),
                            ("Dame", "Dame"),
                            ("Dipl Geol", "Dipl Geol"),
                            ("Distinguished Professor", "Distinguished Professor"),
                            (
                                "Distinguished Professor Emeritus",
                                "Distinguished Professor Emeritus",
                            ),
                            ("Doctor", "Doctor"),
                            ("Dr", "Dr"),
                            ("Emeritus Professor", "Emeritus Professor"),
                            ("Emeritus Professor Sir", "Emeritus Professor Sir"),
                            ("E. Professor", "E. Professor"),
                            ("First Lieutenant", "First Lieutenant"),
                            ("Hon.", "Hon."),
                            ("Honorary Professor", "Honorary Professor"),
                            ("Lafaitele", "Lafaitele"),
                            ("Lord", "Lord"),
                            ("Mayor", "Mayor"),
                            ("Miss", "Miss"),
                            ("Monsieur", "Monsieur"),
                            ("Mr", "Mr"),
                            ("Mrs", "Mrs"),
                            ("Ms", "Ms"),
                            ("Msc", "Msc"),
                            ("Mx", "Mx"),
                            ("Pro", "Pro"),
                            ("Prof", "Prof"),
                            ("Prof. Dr.", "Prof. Dr."),
                            ("Professor", "Professor"),
                            ("Professor Dame", "Professor Dame"),
                            ("Professor Doctor", "Professor Doctor"),
                            ("Professor Dr", "Professor Dr"),
                            ("Professor Dr Dr", "Professor Dr Dr"),
                            ("Professor Emerita", "Professor Emerita"),
                            ("Professor Emeritus", "Professor Emeritus"),
                            ("Professor Sir", "Professor Sir"),
                            ("Reverend", "Reverend"),
                            ("Romain", "Romain"),
                            ("Rt Hon", "Rt Hon"),
                            ("Rt Hon Sir", "Rt Hon Sir"),
                            ("Sir", "Sir"),
                            ("The Hon", "The Hon"),
                        ],
                        max_length=35,
                        null=True,
                    ),
                ),
                ("initials", models.CharField(blank=True, max_length=15, null=True)),
                ("firstname", models.CharField(blank=True, max_length=30, null=True)),
                ("lastname", models.CharField(blank=True, max_length=50, null=True)),
                ("salutation", models.CharField(blank=True, max_length=100, null=True)),
                ("other_names", models.CharField(blank=True, max_length=200, null=True)),
                ("friendly_name", models.CharField(blank=True, max_length=50, null=True)),
                ("label_name", models.CharField(blank=True, max_length=120, null=True)),
                ("source_code", models.CharField(blank=True, max_length=3, null=True)),
                ("institution", models.CharField(blank=True, max_length=120, null=True)),
                ("department", models.CharField(blank=True, max_length=120, null=True)),
                ("position", models.CharField(blank=True, max_length=80, null=True)),
                ("address", models.TextField(blank=True, editable=False, null=True)),
                ("delivery", models.TextField(blank=True, editable=False, null=True)),
                ("postal_address", models.TextField(blank=True, editable=False, null=True)),
                ("home_address", models.TextField(blank=True, editable=False, null=True)),
                ("city", models.CharField(blank=True, editable=False, max_length=100, null=True)),
                (
                    "country_name",
                    models.CharField(blank=True, editable=False, max_length=200, null=True),
                ),
                (
                    "postcode",
                    models.CharField(blank=True, editable=False, max_length=40, null=True),
                ),
                ("phone", models.CharField(blank=True, editable=False, max_length=20, null=True)),
                ("fax", models.CharField(blank=True, editable=False, max_length=20, null=True)),
                (
                    "phone_pvt",
                    models.CharField(blank=True, editable=False, max_length=20, null=True),
                ),
                (
                    "work_phone",
                    models.CharField(blank=True, editable=False, max_length=120, null=True),
                ),
                (
                    "extension",
                    models.CharField(blank=True, editable=False, max_length=5, null=True),
                ),
                (
                    "home_phone",
                    models.CharField(blank=True, editable=False, max_length=80, null=True),
                ),
                (
                    "mobile_phone",
                    models.CharField(blank=True, editable=False, max_length=80, null=True),
                ),
                ("email", models.CharField(blank=True, max_length=60, null=True)),
                ("active", models.BooleanField()),
                ("notes", models.TextField(blank=True, null=True)),
                ("publish", models.BooleanField()),
                (
                    "rcc_comment",
                    models.TextField(blank=True, null=True, verbose_name="RCC comments"),
                ),
                ("gender", models.CharField(blank=True, max_length=1, null=True)),
                ("date_of_birth", models.DateField(blank=True, null=True)),
                ("maori_descent", models.BooleanField(blank=True, null=True)),
                ("year_hipd", models.IntegerField(blank=True, null=True)),
                ("year_hipd_since", models.IntegerField(blank=True, null=True)),
                ("marsden_newsletter", models.BooleanField(blank=True, null=True)),
                ("year_added", models.IntegerField(blank=True, null=True)),
                ("use_when", models.CharField(blank=True, max_length=20, null=True)),
                ("url", models.CharField(blank=True, max_length=150, null=True)),
                ("date_added", models.DateField(blank=True, null=True)),
                ("date_changed", models.DateField(blank=True, null=True)),
                ("ref_update_request", models.BooleanField(blank=True, null=True)),
                ("date_update_request", models.DateField(blank=True, null=True)),
                ("phd_date", models.DateField(blank=True, null=True)),
                ("phd_years_since", models.IntegerField(blank=True, null=True)),
                (
                    "phd_exemption_requested",
                    models.BooleanField(blank=True, default=False, null=True),
                ),
                (
                    "phd_exemption_granted",
                    models.BooleanField(blank=True, default=False, null=True),
                ),
                ("phd_exemption_reason", models.TextField(blank=True, null=True)),
                ("residency_status", models.CharField(blank=True, max_length=32, null=True)),
                ("residency_years", models.IntegerField(blank=True, null=True)),
                ("degree_year", models.CharField(blank=True, max_length=16, null=True)),
            ],
            options={
                "db_table": "person",
            },
        ),
        migrations.CreateModel(
            name="Proposal",
            fields=[
                (
                    "id",
                    models.AutoField(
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
                            ("submitted", "submitted"),
                            ("accepted", "accepted"),
                            ("released", "released"),
                            ("archived", "archived"),
                        ],
                        default="new",
                        max_length=100,
                        no_check_for_status=True,
                    ),
                ),
                ("number", models.CharField(max_length=40, unique=True)),
                (
                    "portal_number",
                    models.CharField(
                        blank=True, max_length=10, null=True, verbose_name="Portal proposal ID"
                    ),
                ),
                ("source_code", models.CharField(blank=True, max_length=3, null=True)),
                ("year", models.CharField(max_length=4)),
                ("principal_code", models.CharField(blank=True, max_length=8, null=True)),
                ("coordinator_code", models.CharField(blank=True, max_length=8, null=True)),
                ("project_title", models.CharField(blank=True, max_length=500, null=True)),
                (
                    "decision",
                    model_utils.fields.StatusField(
                        blank=True,
                        choices=[
                            ("B&B", "B&B"),
                            ("BMS", "BMS"),
                            ("CMP", "CMP"),
                            ("EEB", "EEB"),
                            ("EHB", "EHB"),
                            ("EIS", "EIS"),
                            ("ESA", "ESA"),
                            ("HUM", "HUM"),
                            ("Int", "Int"),
                            ("LFS", "LFS"),
                            ("MFC", "MFC"),
                            ("MIS", "MIS"),
                            ("No", "No"),
                            ("PCB", "PCB"),
                            ("PSE", "PSE"),
                            ("SOC", "SOC"),
                            ("Yes", "Yes"),
                        ],
                        default="B&B",
                        max_length=100,
                        no_check_for_status=True,
                        null=True,
                    ),
                ),
                ("active", models.BooleanField()),
                ("panel_list", models.CharField(blank=True, max_length=30, null=True)),
                (
                    "funds_requested",
                    models.DecimalField(blank=True, decimal_places=2, max_digits=15, null=True),
                ),
                ("notes", models.TextField(blank=True, null=True)),
                ("category", models.CharField(blank=True, max_length=2, null=True)),
                ("keyword_list", models.CharField(blank=True, max_length=255, null=True)),
                ("seo_keyword_list", models.CharField(blank=True, max_length=800, null=True)),
                ("summary", models.TextField(blank=True, null=True)),
                ("abstract", models.TextField(blank=True, null=True)),
                ("quartile", models.CharField(blank=True, max_length=50, null=True)),
                (
                    "pi_title",
                    models.CharField(
                        blank=True,
                        choices=[
                            ("Professor", "Professor"),
                            ("Dr", "Dr"),
                            ("Associate Professor", "Associate Professor"),
                        ],
                        max_length=255,
                        null=True,
                    ),
                ),
                ("part_time", models.BooleanField(blank=True, null=True)),
                ("return_to_nz", models.BooleanField(blank=True, null=True)),
                ("is_employed", models.BooleanField(blank=True, null=True)),
                ("long_list", models.BooleanField(blank=True, null=True)),
                ("interview_list", models.BooleanField(blank=True, null=True)),
                ("fellows_list", models.BooleanField(blank=True, null=True)),
                ("is_phd_exempt", models.BooleanField(blank=True, null=True)),
                ("fund_period", models.IntegerField(blank=True, null=True)),
                ("duration", models.DurationField(blank=True, null=True)),
                ("catalyst_stream", models.CharField(blank=True, max_length=10, null=True)),
                ("start_date", models.DateField(blank=True, null=True)),
                ("fund_type", models.CharField(blank=True, max_length=10, null=True)),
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
            ],
            options={
                "db_table": "proposal",
            },
            bases=(stage.models.ProposalMixin, models.Model),
        ),
        migrations.CreateModel(
            name="PublicationType",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("code", models.CharField(max_length=2, unique=True)),
                ("description", models.CharField(blank=True, max_length=100, null=True)),
            ],
            options={
                "db_table": "publication_type",
            },
        ),
        migrations.CreateModel(
            name="Qualification",
            fields=[
                (
                    "code",
                    stage.models.FixedCharField(max_length=2, primary_key=True, serialize=False),
                ),
                ("description", models.CharField(max_length=100)),
                ("definition", models.TextField(blank=True, max_length=100, null=True)),
                (
                    "is_nzqf",
                    models.BooleanField(
                        default=True,
                        verbose_name="the New Zealand Qualifications Framework Qualification level",
                    ),
                ),
            ],
            options={
                "db_table": "qualification",
                "ordering": ["definition"],
            },
        ),
        migrations.CreateModel(
            name="Rcc",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("rcc", models.CharField(max_length=8)),
                ("description", models.CharField(blank=True, max_length=80, null=True)),
                ("source", models.CharField(blank=True, max_length=255, null=True)),
                ("code", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "verbose_name": "RCC",
                "verbose_name_plural": "RCCs",
                "db_table": "rcc",
            },
        ),
        migrations.CreateModel(
            name="ReportContent",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "report_id",
                    models.CharField(blank=True, max_length=255, null=True, unique=True),
                ),
                ("ja", models.IntegerField(blank=True, null=True)),
                ("cp", models.IntegerField(blank=True, null=True)),
                ("bk", models.IntegerField(blank=True, null=True)),
                ("bc", models.IntegerField(blank=True, null=True)),
                ("international_collaborations", models.IntegerField(blank=True, null=True)),
                ("awards", models.IntegerField(blank=True, null=True)),
                ("international_exchanges", models.IntegerField(blank=True, null=True)),
                ("natinal_conference_presenations", models.IntegerField(blank=True, null=True)),
                (
                    "international_conference_presentations",
                    models.IntegerField(blank=True, null=True),
                ),
                ("other", models.CharField(blank=True, max_length=255, null=True)),
                ("outreach", models.IntegerField(blank=True, null=True)),
                ("media_work", models.IntegerField(blank=True, null=True)),
                ("employment_post_award", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "db_table": "report_content",
            },
        ),
        migrations.CreateModel(
            name="ReportType",
            fields=[
                (
                    "code",
                    stage.models.FixedCharField(max_length=1, primary_key=True, serialize=False),
                ),
                ("description", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "db_table": "report_type",
            },
        ),
        migrations.CreateModel(
            name="RftContrib",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("category", models.CharField(blank=True, max_length=255, null=True, unique=True)),
                ("duration", models.IntegerField(blank=True, null=True)),
                ("rft_contribution", models.FloatField(blank=True, null=True)),
                ("fund_activity", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "db_table": "rft_contrib",
            },
        ),
        migrations.CreateModel(
            name="RoleType",
            fields=[
                (
                    "code",
                    stage.models.FixedCharField(max_length=2, primary_key=True, serialize=False),
                ),
                ("name", models.CharField(blank=True, max_length=255, null=True)),
                ("description", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "db_table": "role_type",
            },
        ),
        migrations.CreateModel(
            name="Seo",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("code", models.CharField(max_length=255, unique=True)),
                ("description", models.CharField(blank=True, max_length=150, null=True)),
                ("source", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "verbose_name": "SEO",
                "verbose_name_plural": "SEOs",
                "db_table": "socio_economic_objective",
            },
        ),
        migrations.CreateModel(
            name="TypeOfActivity",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("code", models.CharField(max_length=255, unique=True)),
                ("description", models.CharField(blank=True, max_length=255, null=True)),
                ("source", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "verbose_name_plural": "type of activities",
                "db_table": "type_of_activity",
            },
        ),
        migrations.CreateModel(
            name="VisionMatauranga",
            fields=[
                ("code", models.CharField(max_length=3, primary_key=True, serialize=False)),
                ("framework", models.CharField(blank=True, max_length=255, null=True)),
                ("description", models.TextField(blank=True, null=True)),
            ],
            options={
                "verbose_name": "Vision Mātauranga",
                "db_table": "vision_matauranga",
            },
        ),
        migrations.CreateModel(
            name="Source",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("code", stage.models.FixedCharField(max_length=3, unique=True)),
                ("is_active", models.BooleanField()),
                ("institution", models.CharField(blank=True, max_length=255, null=True)),
                ("legal_name", models.CharField(blank=True, max_length=255, null=True)),
                ("alt_name", models.CharField(blank=True, max_length=100, null=True)),
                ("grid", models.CharField(blank=True, max_length=15, null=True)),
                ("ror", models.CharField(blank=True, max_length=25, null=True)),
                ("gst", models.CharField(blank=True, max_length=11, null=True)),
                ("nzbn", models.CharField(blank=True, max_length=13, null=True)),
                ("charities_registration", models.CharField(blank=True, max_length=7, null=True)),
                ("coordinator_code", models.CharField(blank=True, max_length=8, null=True)),
                ("nz_ris_type", models.CharField(blank=True, max_length=4, null=True)),
                ("address", models.TextField(blank=True, null=True)),
                ("city", models.CharField(blank=True, max_length=255, null=True)),
                ("website", models.CharField(blank=True, max_length=255, null=True)),
                ("description", models.TextField(blank=True, null=True)),
                ("notes", models.TextField(blank=True, null=True)),
                ("last_registration", models.IntegerField(blank=True, null=True)),
                ("generate_from", models.IntegerField(blank=True, null=True)),
                ("generate_to", models.IntegerField(blank=True, null=True)),
                ("contract_no", models.IntegerField(blank=True, null=True)),
                ("c_year", models.IntegerField(blank=True, null=True)),
                ("sector", models.CharField(blank=True, max_length=50, null=True)),
                ("provider_type", models.CharField(blank=True, max_length=50, null=True)),
                (
                    "coordinator",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="coordinator_for_sources",
                        to="stage.person",
                    ),
                ),
                (
                    "country",
                    models.ForeignKey(
                        blank=True,
                        db_column="country",
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="+",
                        to="stage.country",
                    ),
                ),
            ],
            options={
                "db_table": "source",
            },
        ),
        migrations.CreateModel(
            name="Recognition",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "recognized_in",
                    models.PositiveSmallIntegerField(
                        blank=True, null=True, verbose_name="year of recognition"
                    ),
                ),
                (
                    "amount",
                    models.DecimalField(
                        blank=True,
                        decimal_places=2,
                        max_digits=9,
                        null=True,
                        verbose_name="amount",
                    ),
                ),
                (
                    "currency",
                    models.CharField(
                        blank=True, max_length=3, null=True, verbose_name="Currency code"
                    ),
                ),
                ("put_code", models.PositiveIntegerField(blank=True, editable=False, null=True)),
                (
                    "award",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.award",
                        verbose_name="award",
                    ),
                ),
                (
                    "awarded_by",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.source",
                        verbose_name="awarded by",
                    ),
                ),
                (
                    "person",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="recognitions",
                        to="stage.person",
                    ),
                ),
            ],
            options={
                "db_table": "recognition",
            },
        ),
        migrations.CreateModel(
            name="PublicationStatus",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("code", models.CharField(db_index=True, max_length=3)),
                ("description", models.CharField(blank=True, max_length=100, null=True)),
                (
                    "type",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.DO_NOTHING, to="stage.publicationtype"
                    ),
                ),
            ],
            options={
                "verbose_name_plural": "publication statuses",
                "db_table": "publication_status",
                "unique_together": {("type", "code")},
            },
        ),
        migrations.CreateModel(
            name="Publication",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "doi",
                    models.CharField(
                        blank=True,
                        help_text="Digital Object Identifier (DOI)",
                        max_length=400,
                        null=True,
                    ),
                ),
                ("rsnz_ref", models.IntegerField(blank=True, null=True)),
                ("contract_number", models.CharField(blank=True, max_length=40, null=True)),
                ("status_date", models.DateField(blank=True, null=True)),
                ("title", models.CharField(blank=True, max_length=255, null=True)),
                ("title2", models.CharField(blank=True, max_length=100, null=True)),
                ("host", models.CharField(blank=True, max_length=100, null=True)),
                ("journal", models.CharField(blank=True, max_length=100, null=True)),
                ("publisher", models.CharField(blank=True, max_length=100, null=True)),
                ("editor", models.CharField(blank=True, max_length=100, null=True)),
                ("location", models.CharField(blank=True, max_length=60, null=True)),
                ("url", models.CharField(blank=True, max_length=150, null=True)),
                ("volume", models.CharField(blank=True, max_length=10, null=True)),
                ("year_ref", models.IntegerField(blank=True, null=True)),
                ("page_ref", models.CharField(blank=True, max_length=14, null=True)),
                ("host_ref", models.CharField(blank=True, max_length=10, null=True)),
                ("citations", models.IntegerField(blank=True, null=True)),
                ("citations_date", models.DateField(blank=True, null=True)),
                ("abstract", models.TextField(blank=True, null=True)),
                ("uid", models.CharField(blank=True, max_length=9, null=True)),
                ("updated_at", models.DateTimeField(blank=True, null=True)),
                ("impact_factor", models.IntegerField(blank=True, null=True)),
                ("impact_year", models.IntegerField(blank=True, null=True)),
                ("xcr", models.FloatField(blank=True, null=True)),
                ("isi_loc", models.CharField(blank=True, max_length=50, null=True)),
                (
                    "contract",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.contract",
                    ),
                ),
                (
                    "status",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        to="stage.publicationstatus",
                    ),
                ),
                (
                    "type",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        to="stage.publicationtype",
                    ),
                ),
            ],
            options={
                "db_table": "publication",
            },
        ),
        migrations.CreateModel(
            name="ProposalVisionMataurangaNotes",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("proposal_number", models.CharField(blank=True, max_length=40, null=True)),
                ("notes", models.TextField(blank=True, null=True)),
                (
                    "proposal",
                    models.OneToOneField(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.proposal",
                    ),
                ),
            ],
            options={
                "db_table": "proposal_vm_notes",
            },
        ),
        migrations.CreateModel(
            name="ProposalVisionMatauranga",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("proposal_number", models.CharField(blank=True, max_length=40, null=True)),
                ("share", models.PositiveSmallIntegerField(blank=True, default=100, null=True)),
                (
                    "proposal",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE, to="stage.proposal"
                    ),
                ),
                (
                    "vision_matauranga",
                    models.ForeignKey(
                        db_column="vision_matauranga",
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.visionmatauranga",
                    ),
                ),
            ],
            options={
                "db_table": "proposal_vm",
                "unique_together": {("proposal", "vision_matauranga")},
            },
        ),
        migrations.CreateModel(
            name="ProposalToa",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("share", models.IntegerField(blank=True, default=None, null=True)),
                (
                    "proposal",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE, to="stage.proposal"
                    ),
                ),
                (
                    "toa",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.typeofactivity",
                        verbose_name="TOA",
                    ),
                ),
            ],
            options={
                "verbose_name": "proposl TOA",
                "verbose_name_plural": "proposl TOAes",
                "db_table": "proposal_toa",
                "unique_together": {("proposal", "toa")},
            },
        ),
        migrations.CreateModel(
            name="ProposalSeo",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("share", models.IntegerField(blank=True, default=None, null=True)),
                (
                    "proposal",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE, to="stage.proposal"
                    ),
                ),
                (
                    "seo",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.seo",
                        verbose_name="SEO",
                    ),
                ),
            ],
            options={
                "verbose_name": "proposal SEO",
                "verbose_name_plural": "proposal SEOs",
                "db_table": "proposal_seo",
                "unique_together": {("proposal", "seo")},
            },
        ),
        migrations.CreateModel(
            name="ProposalRcc",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("share", models.IntegerField(blank=True, default=None, null=True)),
                (
                    "proposal",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE, to="stage.proposal"
                    ),
                ),
                (
                    "rcc",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.rcc",
                        verbose_name="RCC",
                    ),
                ),
            ],
            options={
                "verbose_name": "proposal RCC",
                "verbose_name_plural": "proposal RCCs",
                "db_table": "proposal_rcc",
                "unique_together": {("proposal", "rcc")},
            },
        ),
        migrations.CreateModel(
            name="ProposalFor",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("share", models.IntegerField(blank=True, default=None, null=True)),
                (
                    "code",
                    models.ForeignKey(
                        db_column="code",
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.fieldofresearch",
                        verbose_name="FOR",
                    ),
                ),
                (
                    "proposal",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE, to="stage.proposal"
                    ),
                ),
            ],
            options={
                "verbose_name": "proposal FOR",
                "verbose_name_plural": "proposal FORs",
                "db_table": "proposal_for",
                "unique_together": {("proposal", "code")},
            },
        ),
        migrations.CreateModel(
            name="ProposalExchange",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("proposal_number", models.CharField(blank=True, max_length=40, null=True)),
                ("traveller", models.CharField(blank=True, max_length=255, null=True)),
                ("country_name", models.CharField(blank=True, max_length=255, null=True)),
                ("start_date", models.DateField(blank=True, null=True)),
                ("duration_days", models.PositiveSmallIntegerField(blank=True, null=True)),
                (
                    "country",
                    models.ForeignKey(
                        blank=True,
                        db_column="country",
                        null=True,
                        on_delete=django.db.models.deletion.SET_NULL,
                        related_name="proposal_exchanges",
                        to="stage.country",
                    ),
                ),
                (
                    "proposal",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="exchanges",
                        to="stage.proposal",
                    ),
                ),
            ],
            options={
                "db_table": "proposal_exchange",
            },
        ),
        migrations.AddField(
            model_name="proposal",
            name="fors",
            field=models.ManyToManyField(
                blank=True,
                related_name="proposals",
                through="stage.ProposalFor",
                to="stage.fieldofresearch",
                verbose_name="FORs",
            ),
        ),
        migrations.AddField(
            model_name="proposal",
            name="fund",
            field=models.ForeignKey(
                blank=True, null=True, on_delete=django.db.models.deletion.CASCADE, to="stage.fund"
            ),
        ),
        migrations.AddField(
            model_name="proposal",
            name="keywords",
            field=taggit.managers.TaggableManager(
                blank=True,
                help_text="A comma-separated list of tags.",
                through="stage.KeywordedItem",
                to="stage.Keyword",
                verbose_name="Keywords",
            ),
        ),
        migrations.AddField(
            model_name="proposal",
            name="panels",
            field=models.ManyToManyField(
                blank=True, db_table="panel_proposal", related_name="proposals", to="stage.panel"
            ),
        ),
        migrations.AddField(
            model_name="proposal",
            name="principal",
            field=models.ForeignKey(
                blank=True,
                null=True,
                on_delete=django.db.models.deletion.CASCADE,
                related_name="principal_for",
                to="stage.person",
            ),
        ),
        migrations.AddField(
            model_name="proposal",
            name="rccs",
            field=models.ManyToManyField(
                blank=True,
                related_name="proposals",
                through="stage.ProposalRcc",
                to="stage.rcc",
                verbose_name="RCCs",
            ),
        ),
        migrations.AddField(
            model_name="proposal",
            name="seo_keywords",
            field=models.ManyToManyField(
                db_table="proposal_seo_keyword",
                related_name="+",
                to="stage.keyword",
                verbose_name="SEO Keywords",
            ),
        ),
        migrations.AddField(
            model_name="proposal",
            name="seos",
            field=models.ManyToManyField(
                blank=True,
                related_name="proposals",
                through="stage.ProposalSeo",
                to="stage.seo",
                verbose_name="SEOs",
            ),
        ),
        migrations.AddField(
            model_name="proposal",
            name="source",
            field=models.ForeignKey(
                blank=True,
                null=True,
                on_delete=django.db.models.deletion.CASCADE,
                related_name="proposals",
                to="stage.source",
            ),
        ),
        migrations.AddField(
            model_name="proposal",
            name="toas",
            field=models.ManyToManyField(
                blank=True,
                related_name="proposals",
                through="stage.ProposalToa",
                to="stage.typeofactivity",
                verbose_name="TOAes",
            ),
        ),
        migrations.AddField(
            model_name="proposal",
            name="vms",
            field=models.ManyToManyField(
                blank=True,
                related_name="proposals",
                through="stage.ProposalVisionMatauranga",
                to="stage.visionmatauranga",
            ),
        ),
        migrations.CreateModel(
            name="PersonRcc",
            fields=[
                (
                    "id",
                    models.AutoField(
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
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.rcc",
                        verbose_name="RCC",
                    ),
                ),
            ],
            options={
                "verbose_name": "person RCC",
                "verbose_name_plural": "person RCCs",
                "db_table": "person_rcc",
                "unique_together": {("person", "rcc")},
            },
        ),
        migrations.CreateModel(
            name="PersonIwi",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("rank", models.IntegerField(blank=True, default=True, null=True)),
                ("last_change", models.DateTimeField(blank=True, default=True, null=True)),
                ("who", models.CharField(blank=True, default=True, max_length=255, null=True)),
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
        migrations.CreateModel(
            name="PersonIdentifierType",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("code", models.CharField(blank=True, max_length=2, null=True)),
                ("description", models.CharField(max_length=40)),
                ("definition", models.TextField(blank=True, max_length=200, null=True)),
            ],
            options={
                "db_table": "person_identifier_type",
                "ordering": ["description"],
                "unique_together": {("code", "description")},
            },
        ),
        migrations.CreateModel(
            name="PersonIdentifier",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("value", models.CharField(max_length=100, verbose_name="value")),
                (
                    "put_code",
                    models.PositiveIntegerField(
                        blank=True, editable=False, null=True, verbose_name="put-code"
                    ),
                ),
                (
                    "code",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        to="stage.personidentifiertype",
                        verbose_name="type",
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
                "db_table": "person_identifier",
            },
        ),
        migrations.CreateModel(
            name="PersonFor",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "code",
                    models.ForeignKey(
                        db_column="code",
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.fieldofresearch",
                        verbose_name="FOR",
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
                "verbose_name": "person FOR",
                "verbose_name_plural": "person FORs",
                "db_table": "person_for",
                "unique_together": {("person", "code")},
            },
        ),
        migrations.CreateModel(
            name="PersonEthnicity",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("rank", models.IntegerField(blank=True, default=None, null=True)),
                ("last_change", models.DateTimeField(blank=True, default=None, null=True)),
                ("who", models.CharField(blank=True, default=None, max_length=255, null=True)),
                (
                    "ethnicity",
                    models.ForeignKey(
                        db_column="ethnicity",
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.ethnicity",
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
                "unique_together": {("person", "ethnicity")},
            },
        ),
        migrations.CreateModel(
            name="PersonEmailAddress",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "email",
                    models.EmailField(help_text="Email Address", max_length=254, unique=True),
                ),
                ("primary", models.BooleanField(default=False)),
                (
                    "person",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="emails",
                        to="stage.person",
                    ),
                ),
                (
                    "source",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.SET_NULL,
                        related_name="person_email_addressees",
                        to="stage.source",
                    ),
                ),
            ],
            options={
                "db_table": "person_email_address",
            },
        ),
        migrations.CreateModel(
            name="PersonCareerStage",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "year_achieved",
                    models.PositiveSmallIntegerField(
                        blank=True,
                        help_text="Year that you first attained the career stage",
                        null=True,
                        validators=[
                            django.core.validators.MinValueValidator(1900),
                            django.core.validators.MaxValueValidator(2100),
                        ],
                        verbose_name="year achieved",
                    ),
                ),
                (
                    "career_stage",
                    models.ForeignKey(
                        db_column="career_stage",
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.careerstage",
                        verbose_name="career stage",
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
                "db_table": "person_career_stage",
            },
        ),
        migrations.CreateModel(
            name="PersonAddress",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "type",
                    models.CharField(
                        blank=True,
                        choices=[
                            ("home", "Home"),
                            ("delivery", "Delivery"),
                            ("postal", "Postal"),
                            ("primary", "Primary"),
                            ("work", "Work"),
                            ("other", "Other"),
                        ],
                        max_length=20,
                        null=True,
                    ),
                ),
                ("lines", models.TextField(blank=True, null=True, verbose_name="Address lines")),
                ("city", models.CharField(blank=True, max_length=100, null=True)),
                ("country_name", models.CharField(blank=True, max_length=200, null=True)),
                ("postcode", models.CharField(blank=True, max_length=40, null=True)),
                (
                    "country",
                    models.ForeignKey(
                        blank=True,
                        db_column="country",
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="+",
                        to="stage.country",
                    ),
                ),
                (
                    "person",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="addresses",
                        to="stage.person",
                    ),
                ),
                (
                    "source",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.SET_NULL,
                        related_name="person_addresses",
                        to="stage.source",
                    ),
                ),
            ],
            options={
                "db_table": "person_address",
            },
        ),
        migrations.AddField(
            model_name="person",
            name="affiliations",
            field=models.ManyToManyField(
                blank=True, through="stage.Affiliation", to="stage.source"
            ),
        ),
        migrations.AddField(
            model_name="person",
            name="career_stages",
            field=models.ManyToManyField(
                blank=True,
                through="stage.PersonCareerStage",
                to="stage.careerstage",
                verbose_name="career stages",
            ),
        ),
        migrations.AddField(
            model_name="person",
            name="country",
            field=models.ForeignKey(
                blank=True,
                db_column="country",
                editable=False,
                null=True,
                on_delete=django.db.models.deletion.CASCADE,
                related_name="+",
                to="stage.country",
            ),
        ),
        migrations.AddField(
            model_name="person",
            name="ethnicities",
            field=models.ManyToManyField(through="stage.PersonEthnicity", to="stage.ethnicity"),
        ),
        migrations.AddField(
            model_name="person",
            name="external_ids",
            field=models.ManyToManyField(
                blank=True,
                through="stage.PersonIdentifier",
                to="stage.personidentifiertype",
                verbose_name="external IDs",
            ),
        ),
        migrations.AddField(
            model_name="person",
            name="fors",
            field=models.ManyToManyField(
                through="stage.PersonFor", to="stage.fieldofresearch", verbose_name="FORs"
            ),
        ),
        migrations.AddField(
            model_name="person",
            name="iwies",
            field=models.ManyToManyField(through="stage.PersonIwi", to="stage.iwi"),
        ),
        migrations.AddField(
            model_name="person",
            name="rccs",
            field=models.ManyToManyField(
                through="stage.PersonRcc", to="stage.rcc", verbose_name="RCCs"
            ),
        ),
        migrations.AddField(
            model_name="person",
            name="source",
            field=models.ForeignKey(
                blank=True,
                null=True,
                on_delete=django.db.models.deletion.SET_NULL,
                related_name="people",
                to="stage.source",
            ),
        ),
        migrations.CreateModel(
            name="Panellist",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "role",
                    models.CharField(
                        blank=True,
                        choices=[
                            ("Co-convenor", "Co-convenor"),
                            ("Chair", "Chair"),
                            ("Convenor", "Convenor"),
                            ("Co-Convenor", "Co-Convenor"),
                            ("Panellist", "Panellist"),
                            ("Committee", "Committee"),
                        ],
                        max_length=20,
                        null=True,
                    ),
                ),
                ("elected_on", models.DateField(blank=True, null=True)),
                ("expires_on", models.DateField(blank=True, null=True)),
                ("is_active", models.BooleanField()),
                ("fund_type", models.CharField(blank=True, max_length=255, null=True)),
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
                    "panel",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="+",
                        to="stage.panel",
                    ),
                ),
                (
                    "person",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="+",
                        to="stage.person",
                    ),
                ),
            ],
            options={
                "db_table": "panellist",
                "unique_together": {("panel", "person", "elected_on", "expires_on")},
            },
        ),
        migrations.AddField(
            model_name="panel",
            name="panellista",
            field=models.ManyToManyField(
                related_name="panels", through="stage.Panellist", to="stage.person"
            ),
        ),
        migrations.CreateModel(
            name="HistoricalProposalTeam",
            fields=[
                (
                    "id",
                    models.IntegerField(
                        auto_created=True, blank=True, db_index=True, verbose_name="ID"
                    ),
                ),
                ("proposal_number", models.CharField(blank=True, max_length=40, null=True)),
                ("person_code", models.CharField(blank=True, max_length=8, null=True)),
                ("period", models.IntegerField(blank=True, null=True)),
                (
                    "position",
                    models.IntegerField(blank=True, help_text="Position in Team", null=True),
                ),
                ("is_postdoc", models.BooleanField(blank=True, default=False, null=True)),
                (
                    "fte",
                    models.FloatField(blank=True, help_text="Full Time Equivalent", null=True),
                ),
                ("history_id", models.AutoField(primary_key=True, serialize=False)),
                ("history_date", models.DateTimeField()),
                ("history_change_reason", models.CharField(max_length=100, null=True)),
                (
                    "history_type",
                    models.CharField(
                        choices=[("+", "Created"), ("~", "Changed"), ("-", "Deleted")],
                        max_length=1,
                    ),
                ),
                (
                    "history_user",
                    models.ForeignKey(
                        null=True,
                        on_delete=django.db.models.deletion.SET_NULL,
                        related_name="+",
                        to=settings.AUTH_USER_MODEL,
                    ),
                ),
                (
                    "person",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.person",
                    ),
                ),
                (
                    "proposal",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.proposal",
                    ),
                ),
                (
                    "role",
                    models.ForeignKey(
                        blank=True,
                        db_column="role",
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.roletype",
                    ),
                ),
            ],
            options={
                "verbose_name": "historical proposal team",
                "db_table": "proposal_team_history",
                "ordering": ("-history_date", "-history_id"),
                "get_latest_by": "history_date",
            },
            bases=(simple_history.models.HistoricalChanges, models.Model),
        ),
        migrations.CreateModel(
            name="HistoricalProposalRcc",
            fields=[
                (
                    "id",
                    models.IntegerField(
                        auto_created=True, blank=True, db_index=True, verbose_name="ID"
                    ),
                ),
                ("share", models.IntegerField(blank=True, default=None, null=True)),
                ("history_id", models.AutoField(primary_key=True, serialize=False)),
                ("history_date", models.DateTimeField()),
                ("history_change_reason", models.CharField(max_length=100, null=True)),
                (
                    "history_type",
                    models.CharField(
                        choices=[("+", "Created"), ("~", "Changed"), ("-", "Deleted")],
                        max_length=1,
                    ),
                ),
                (
                    "history_user",
                    models.ForeignKey(
                        null=True,
                        on_delete=django.db.models.deletion.SET_NULL,
                        related_name="+",
                        to=settings.AUTH_USER_MODEL,
                    ),
                ),
                (
                    "proposal",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.proposal",
                    ),
                ),
                (
                    "rcc",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.rcc",
                        verbose_name="RCC",
                    ),
                ),
            ],
            options={
                "verbose_name": "historical proposal RCC",
                "db_table": "proposal_rcc_history",
                "ordering": ("-history_date", "-history_id"),
                "get_latest_by": "history_date",
            },
            bases=(simple_history.models.HistoricalChanges, models.Model),
        ),
        migrations.CreateModel(
            name="HistoricalProposal_panels",
            fields=[
                (
                    "id",
                    models.IntegerField(
                        auto_created=True, blank=True, db_index=True, verbose_name="ID"
                    ),
                ),
                ("history_id", models.AutoField(primary_key=True, serialize=False)),
                ("history_date", models.DateTimeField()),
                ("history_change_reason", models.CharField(max_length=100, null=True)),
                (
                    "history_type",
                    models.CharField(
                        choices=[("+", "Created"), ("~", "Changed"), ("-", "Deleted")],
                        max_length=1,
                    ),
                ),
                (
                    "history_user",
                    models.ForeignKey(
                        null=True,
                        on_delete=django.db.models.deletion.SET_NULL,
                        related_name="+",
                        to=settings.AUTH_USER_MODEL,
                    ),
                ),
                (
                    "panel",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        db_tablespace="",
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.panel",
                    ),
                ),
                (
                    "proposal",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        db_tablespace="",
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.proposal",
                    ),
                ),
            ],
            options={
                "verbose_name": "historical proposal-panel relationship",
                "db_table": "panel_proposal_history",
                "ordering": ("-history_date", "-history_id"),
                "get_latest_by": "history_date",
            },
            bases=(simple_history.models.HistoricalChanges, models.Model),
        ),
        migrations.CreateModel(
            name="HistoricalProposal",
            fields=[
                (
                    "id",
                    models.IntegerField(
                        auto_created=True, blank=True, db_index=True, verbose_name="ID"
                    ),
                ),
                (
                    "state",
                    model_utils.fields.StatusField(
                        choices=[
                            ("new", "new"),
                            ("draft", "draft"),
                            ("preliminary", "preliminary"),
                            ("submitted", "submitted"),
                            ("accepted", "accepted"),
                            ("released", "released"),
                            ("archived", "archived"),
                        ],
                        default="new",
                        max_length=100,
                        no_check_for_status=True,
                    ),
                ),
                ("number", models.CharField(db_index=True, max_length=40)),
                (
                    "portal_number",
                    models.CharField(
                        blank=True, max_length=10, null=True, verbose_name="Portal proposal ID"
                    ),
                ),
                ("source_code", models.CharField(blank=True, max_length=3, null=True)),
                ("year", models.CharField(max_length=4)),
                ("principal_code", models.CharField(blank=True, max_length=8, null=True)),
                ("coordinator_code", models.CharField(blank=True, max_length=8, null=True)),
                ("project_title", models.CharField(blank=True, max_length=500, null=True)),
                (
                    "decision",
                    model_utils.fields.StatusField(
                        blank=True,
                        choices=[
                            ("B&B", "B&B"),
                            ("BMS", "BMS"),
                            ("CMP", "CMP"),
                            ("EEB", "EEB"),
                            ("EHB", "EHB"),
                            ("EIS", "EIS"),
                            ("ESA", "ESA"),
                            ("HUM", "HUM"),
                            ("Int", "Int"),
                            ("LFS", "LFS"),
                            ("MFC", "MFC"),
                            ("MIS", "MIS"),
                            ("No", "No"),
                            ("PCB", "PCB"),
                            ("PSE", "PSE"),
                            ("SOC", "SOC"),
                            ("Yes", "Yes"),
                        ],
                        default="B&B",
                        max_length=100,
                        no_check_for_status=True,
                        null=True,
                    ),
                ),
                ("active", models.BooleanField()),
                ("panel_list", models.CharField(blank=True, max_length=30, null=True)),
                (
                    "funds_requested",
                    models.DecimalField(blank=True, decimal_places=2, max_digits=15, null=True),
                ),
                ("notes", models.TextField(blank=True, null=True)),
                ("category", models.CharField(blank=True, max_length=2, null=True)),
                ("keyword_list", models.CharField(blank=True, max_length=255, null=True)),
                ("seo_keyword_list", models.CharField(blank=True, max_length=800, null=True)),
                ("summary", models.TextField(blank=True, null=True)),
                ("abstract", models.TextField(blank=True, null=True)),
                ("quartile", models.CharField(blank=True, max_length=50, null=True)),
                (
                    "pi_title",
                    models.CharField(
                        blank=True,
                        choices=[
                            ("Professor", "Professor"),
                            ("Dr", "Dr"),
                            ("Associate Professor", "Associate Professor"),
                        ],
                        max_length=255,
                        null=True,
                    ),
                ),
                ("part_time", models.BooleanField(blank=True, null=True)),
                ("return_to_nz", models.BooleanField(blank=True, null=True)),
                ("is_employed", models.BooleanField(blank=True, null=True)),
                ("long_list", models.BooleanField(blank=True, null=True)),
                ("interview_list", models.BooleanField(blank=True, null=True)),
                ("fellows_list", models.BooleanField(blank=True, null=True)),
                ("is_phd_exempt", models.BooleanField(blank=True, null=True)),
                ("fund_period", models.IntegerField(blank=True, null=True)),
                ("duration", models.DurationField(blank=True, null=True)),
                ("catalyst_stream", models.CharField(blank=True, max_length=10, null=True)),
                ("start_date", models.DateField(blank=True, null=True)),
                ("fund_type", models.CharField(blank=True, max_length=10, null=True)),
                ("history_id", models.AutoField(primary_key=True, serialize=False)),
                ("history_date", models.DateTimeField()),
                ("history_change_reason", models.CharField(max_length=100, null=True)),
                (
                    "history_type",
                    models.CharField(
                        choices=[("+", "Created"), ("~", "Changed"), ("-", "Deleted")],
                        max_length=1,
                    ),
                ),
                (
                    "coordinator",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.person",
                    ),
                ),
                (
                    "fund",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.fund",
                    ),
                ),
                (
                    "history_user",
                    models.ForeignKey(
                        null=True,
                        on_delete=django.db.models.deletion.SET_NULL,
                        related_name="+",
                        to=settings.AUTH_USER_MODEL,
                    ),
                ),
                (
                    "principal",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.person",
                    ),
                ),
                (
                    "source",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.source",
                    ),
                ),
            ],
            options={
                "verbose_name": "historical proposal",
                "db_table": "proposal_history",
                "ordering": ("-history_date", "-history_id"),
                "get_latest_by": "history_date",
            },
            bases=(
                simple_history.models.HistoricalChanges,
                stage.models.ProposalMixin,
                models.Model,
            ),
        ),
        migrations.CreateModel(
            name="HistoricalFundsRequested",
            fields=[
                (
                    "id",
                    models.IntegerField(
                        auto_created=True, blank=True, db_index=True, verbose_name="ID"
                    ),
                ),
                (
                    "state",
                    model_utils.fields.StatusField(
                        choices=[
                            ("new", "new"),
                            ("draft", "draft"),
                            ("preliminary", "preliminary"),
                            ("submitted", "submitted"),
                            ("accepted", "accepted"),
                            ("archived", "archived"),
                        ],
                        default="new",
                        max_length=100,
                        no_check_for_status=True,
                    ),
                ),
                ("period", models.IntegerField(blank=True, null=True)),
                ("year", models.CharField(blank=True, max_length=4, null=True)),
                (
                    "requested",
                    models.DecimalField(blank=True, decimal_places=2, max_digits=15, null=True),
                ),
                ("history_id", models.AutoField(primary_key=True, serialize=False)),
                ("history_date", models.DateTimeField()),
                ("history_change_reason", models.CharField(max_length=100, null=True)),
                (
                    "history_type",
                    models.CharField(
                        choices=[("+", "Created"), ("~", "Changed"), ("-", "Deleted")],
                        max_length=1,
                    ),
                ),
                (
                    "history_user",
                    models.ForeignKey(
                        null=True,
                        on_delete=django.db.models.deletion.SET_NULL,
                        related_name="+",
                        to=settings.AUTH_USER_MODEL,
                    ),
                ),
                (
                    "proposal",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.proposal",
                    ),
                ),
            ],
            options={
                "verbose_name": "historical funds requested",
                "db_table": "funds_requested_history",
                "ordering": ("-history_date", "-history_id"),
                "get_latest_by": "history_date",
            },
            bases=(
                simple_history.models.HistoricalChanges,
                stage.models.FundsRequestedMixin,
                models.Model,
            ),
        ),
        migrations.CreateModel(
            name="HistoricalContract",
            fields=[
                (
                    "id",
                    models.IntegerField(
                        auto_created=True, blank=True, db_index=True, verbose_name="ID"
                    ),
                ),
                ("number", models.CharField(db_index=True, max_length=40)),
                (
                    "refcode",
                    models.CharField(
                        blank=True, help_text="IE-Contracts REFCODE", max_length=40, null=True
                    ),
                ),
                ("year", models.CharField(blank=True, max_length=4, null=True)),
                ("source_code", models.CharField(blank=True, max_length=255, null=True)),
                ("proposal_number", models.CharField(blank=True, max_length=40, null=True)),
                ("principal_code", models.CharField(blank=True, max_length=8, null=True)),
                ("coordinator_code", models.CharField(blank=True, max_length=8, null=True)),
                ("supervisor_code", models.CharField(blank=True, max_length=255, null=True)),
                ("project_title", models.CharField(blank=True, max_length=500, null=True)),
                (
                    "mf_round_yr",
                    models.CharField(
                        blank=True, help_text="MF Funding Round Start", max_length=4, null=True
                    ),
                ),
                ("start_date", models.DateField(blank=True, null=True)),
                ("end_date", models.DateField(blank=True, null=True)),
                ("duration", models.IntegerField(blank=True, null=True)),
                ("notes", models.TextField(blank=True, null=True)),
                ("completed_on", models.DateField(blank=True, null=True)),
                ("seo_list", models.CharField(blank=True, max_length=255, null=True)),
                ("category", models.CharField(blank=True, max_length=2, null=True)),
                ("keyword_list", models.CharField(blank=True, max_length=255, null=True)),
                ("seo_keyword_list", models.CharField(blank=True, max_length=800, null=True)),
                ("fund_code", models.CharField(blank=True, max_length=4, null=True)),
                ("abstract", models.TextField(blank=True, null=True)),
                ("url", models.CharField(blank=True, max_length=120, null=True)),
                ("fin_received", models.BooleanField(blank=True, null=True)),
                ("fin_supp", models.BooleanField(blank=True, null=True)),
                ("code", models.CharField(blank=True, max_length=3, null=True)),
                ("panel_code", models.CharField(blank=True, max_length=3, null=True)),
                ("total_amount", models.IntegerField(blank=True, null=True)),
                ("actual_amount", models.IntegerField(blank=True, null=True)),
                ("currency", models.IntegerField(blank=True, null=True)),
                ("history_change_reason", models.CharField(max_length=400, null=True)),
                ("history_id", models.AutoField(primary_key=True, serialize=False)),
                ("history_date", models.DateTimeField()),
                (
                    "history_type",
                    models.CharField(
                        choices=[("+", "Created"), ("~", "Changed"), ("-", "Deleted")],
                        max_length=1,
                    ),
                ),
                (
                    "coordinator",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.person",
                    ),
                ),
                (
                    "fund",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.fund",
                    ),
                ),
                (
                    "history_user",
                    models.ForeignKey(
                        null=True,
                        on_delete=django.db.models.deletion.SET_NULL,
                        related_name="+",
                        to=settings.AUTH_USER_MODEL,
                    ),
                ),
                (
                    "principal",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.person",
                    ),
                ),
                (
                    "proposal",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.proposal",
                    ),
                ),
                (
                    "source",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.source",
                    ),
                ),
                (
                    "state",
                    django_fsm.FSMKeyField(
                        blank=True,
                        db_column="status",
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.contractstatus",
                    ),
                ),
                (
                    "supervisor",
                    models.ForeignKey(
                        blank=True,
                        db_constraint=False,
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        related_name="+",
                        to="stage.person",
                    ),
                ),
            ],
            options={
                "verbose_name": "historical contract",
                "db_table": "contract_history",
                "ordering": ("-history_date", "-history_id"),
                "get_latest_by": "history_date",
            },
            bases=(
                simple_history.models.HistoricalChanges,
                stage.models.ContractMixin,
                models.Model,
            ),
        ),
        migrations.CreateModel(
            name="FundType",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("category", models.CharField(blank=True, max_length=2, null=True)),
                ("grant", models.CharField(blank=True, max_length=255, null=True)),
            ],
            options={
                "db_table": "fund_type",
                "unique_together": {("category", "grant")},
            },
        ),
        migrations.AddField(
            model_name="fieldofresearch",
            name="rcc",
            field=models.OneToOneField(
                blank=True,
                null=True,
                on_delete=django.db.models.deletion.CASCADE,
                to="stage.rcc",
                verbose_name="RCC",
            ),
        ),
        migrations.CreateModel(
            name="CoordinatorRoleFund",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "coordinator_role",
                    models.ForeignKey(
                        db_column="coordinator_role",
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.coordinatorrole",
                    ),
                ),
                (
                    "fund",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE, to="stage.fund"
                    ),
                ),
            ],
            options={
                "db_table": "coordinator_role_fund",
                "unique_together": {("coordinator_role", "fund")},
            },
        ),
        migrations.AddField(
            model_name="coordinatorrole",
            name="funds",
            field=models.ManyToManyField(
                blank=True,
                related_name="coordinator_roles",
                through="stage.CoordinatorRoleFund",
                to="stage.fund",
            ),
        ),
        migrations.CreateModel(
            name="ContractVisit",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("contract_number", models.CharField(blank=True, max_length=40, null=True)),
                ("proposed_on", models.DateField(blank=True, null=True)),
                ("visited", models.BooleanField()),
                ("visited_on", models.DateField(blank=True, null=True)),
                (
                    "visit_type",
                    models.CharField(
                        blank=True, choices=[("M", "M"), ("F", "F")], max_length=1, null=True
                    ),
                ),
                ("is_completed", models.BooleanField()),
                (
                    "contract",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.contract",
                    ),
                ),
            ],
            options={
                "db_table": "contract_visit",
            },
        ),
        migrations.CreateModel(
            name="ContractPanelAllocation",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("contract_number", models.CharField(blank=True, max_length=40, null=True)),
                ("period", models.IntegerField(blank=True, null=True)),
                ("allocation", models.IntegerField(blank=True, null=True)),
                ("panel_code", models.CharField(blank=True, max_length=3, null=True)),
                (
                    "contract",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.contract",
                    ),
                ),
                (
                    "panel",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.panel",
                    ),
                ),
            ],
            options={
                "db_table": "contract_panel_allocation",
            },
        ),
        migrations.CreateModel(
            name="ContractLog",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("contract_number", models.CharField(blank=True, max_length=40, null=True)),
                ("logged_on", models.DateField(auto_now_add=True, null=True)),
                ("note", models.TextField(blank=True, max_length=250, null=True)),
                ("due_date", models.DateField(blank=True, null=True)),
                (
                    "state",
                    model_utils.fields.StatusField(
                        choices=[
                            ("new", "new"),
                            ("draft", "draft"),
                            ("active", "active"),
                            ("archived", "archived"),
                            ("resolved", "resolved"),
                        ],
                        default="new",
                        max_length=100,
                        no_check_for_status=True,
                    ),
                ),
                (
                    "contract",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.contract",
                    ),
                ),
                (
                    "logged_by",
                    models.ForeignKey(
                        blank=True,
                        default=stage.models.default_user,
                        null=True,
                        on_delete=django.db.models.deletion.PROTECT,
                        related_name="+",
                        to=settings.AUTH_USER_MODEL,
                    ),
                ),
            ],
            options={
                "db_table": "contract_log",
            },
        ),
        migrations.CreateModel(
            name="ContractFor",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "code",
                    models.ForeignKey(
                        db_column="code",
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.fieldofresearch",
                        verbose_name="FOR",
                    ),
                ),
                (
                    "contract",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE, to="stage.contract"
                    ),
                ),
            ],
            options={
                "verbose_name": "contract FOR",
                "verbose_name_plural": "contract FORs",
                "db_table": "contract_for",
                "unique_together": {("contract", "code")},
            },
        ),
        migrations.CreateModel(
            name="ContractExchange",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("contract_number", models.CharField(blank=True, max_length=20, null=True)),
                ("duration_days", models.CharField(blank=True, max_length=255, null=True)),
                ("start_date_value", models.CharField(blank=True, max_length=255, null=True)),
                ("start_date", models.DateField(blank=True, null=True)),
                ("country_name", models.CharField(blank=True, max_length=255, null=True)),
                ("traveller", models.CharField(blank=True, max_length=255, null=True)),
                ("is_reported", models.BooleanField()),
                (
                    "notes",
                    models.CharField(
                        blank=True, help_text="Reported notes", max_length=255, null=True
                    ),
                ),
                (
                    "contract",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="exchanges",
                        to="stage.contract",
                    ),
                ),
                (
                    "country",
                    models.ForeignKey(
                        blank=True,
                        db_column="country",
                        null=True,
                        on_delete=django.db.models.deletion.SET_NULL,
                        related_name="contract_exchanges",
                        to="stage.country",
                    ),
                ),
            ],
            options={
                "db_table": "contract_exchange",
            },
        ),
        migrations.CreateModel(
            name="ContractEvent",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("contract_number", models.CharField(blank=True, max_length=20, null=True)),
                ("event_no", models.IntegerField(blank=True, null=True)),
                ("event_name", models.CharField(blank=True, max_length=255, null=True)),
                ("city", models.CharField(blank=True, max_length=255, null=True)),
                ("from_country_code3", models.CharField(blank=True, max_length=255, null=True)),
                ("to_country_code3", models.CharField(blank=True, max_length=255, null=True)),
                ("start_date", models.DateField(blank=True, null=True)),
                ("end_date", models.DateField(blank=True, null=True)),
                (
                    "predicted_amount",
                    models.DecimalField(blank=True, decimal_places=4, max_digits=10, null=True),
                ),
                ("currency", models.CharField(blank=True, max_length=255, null=True)),
                ("note", models.CharField(blank=True, max_length=255, null=True)),
                (
                    "contract",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.contract",
                    ),
                ),
                (
                    "event_type",
                    models.ForeignKey(
                        blank=True,
                        db_column="event_type",
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="contract_events",
                        to="stage.eventtype",
                    ),
                ),
                (
                    "from_country",
                    models.ForeignKey(
                        blank=True,
                        db_column="from_country",
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="+",
                        to="stage.country",
                    ),
                ),
                (
                    "to_country",
                    models.ForeignKey(
                        blank=True,
                        db_column="to_country",
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="+",
                        to="stage.country",
                    ),
                ),
            ],
            options={
                "db_table": "contract_event",
            },
        ),
        migrations.AddField(
            model_name="contract",
            name="coordinator",
            field=models.ForeignKey(
                blank=True,
                null=True,
                on_delete=django.db.models.deletion.CASCADE,
                related_name="contract_coordinator_for",
                to="stage.person",
            ),
        ),
        migrations.AddField(
            model_name="contract",
            name="fors",
            field=models.ManyToManyField(
                blank=True,
                related_name="contracts",
                through="stage.ContractFor",
                to="stage.fieldofresearch",
            ),
        ),
        migrations.AddField(
            model_name="contract",
            name="fund",
            field=models.ForeignKey(
                blank=True, null=True, on_delete=django.db.models.deletion.CASCADE, to="stage.fund"
            ),
        ),
        migrations.AddField(
            model_name="contract",
            name="keywords",
            field=taggit.managers.TaggableManager(
                help_text="A comma-separated list of tags.",
                through="stage.KeywordedItem",
                to="stage.Keyword",
                verbose_name="Keywords",
            ),
        ),
        migrations.AddField(
            model_name="contract",
            name="panels",
            field=models.ManyToManyField(
                blank=True, db_table="panel_contract", related_name="contracts", to="stage.panel"
            ),
        ),
        migrations.AddField(
            model_name="contract",
            name="principal",
            field=models.ForeignKey(
                blank=True,
                null=True,
                on_delete=django.db.models.deletion.CASCADE,
                related_name="contract_principal_for",
                to="stage.person",
            ),
        ),
        migrations.AddField(
            model_name="contract",
            name="proposal",
            field=models.ForeignKey(
                blank=True,
                null=True,
                on_delete=django.db.models.deletion.CASCADE,
                to="stage.proposal",
            ),
        ),
        migrations.AddField(
            model_name="contract",
            name="rccs",
            field=models.ManyToManyField(
                blank=True, db_table="contract_rcc", related_name="contracts", to="stage.rcc"
            ),
        ),
        migrations.AddField(
            model_name="contract",
            name="seo_keywords",
            field=models.ManyToManyField(
                db_table="contract_seo_keyword",
                related_name="+",
                to="stage.keyword",
                verbose_name="SEO Keywords",
            ),
        ),
        migrations.AddField(
            model_name="contract",
            name="seos",
            field=models.ManyToManyField(
                blank=True,
                db_table="contract_seo",
                related_name="contracts",
                to="stage.seo",
                verbose_name="SEOs",
            ),
        ),
        migrations.AddField(
            model_name="contract",
            name="source",
            field=models.ForeignKey(
                blank=True,
                null=True,
                on_delete=django.db.models.deletion.CASCADE,
                related_name="contracts",
                to="stage.source",
            ),
        ),
        migrations.AddField(
            model_name="contract",
            name="state",
            field=django_fsm.FSMKeyField(
                blank=True,
                db_column="status",
                null=True,
                on_delete=django.db.models.deletion.PROTECT,
                related_name="contracts",
                to="stage.contractstatus",
            ),
        ),
        migrations.AddField(
            model_name="contract",
            name="supervisor",
            field=models.ForeignKey(
                blank=True,
                null=True,
                on_delete=django.db.models.deletion.CASCADE,
                related_name="supervisors",
                to="stage.person",
            ),
        ),
        migrations.CreateModel(
            name="Author",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("pid", models.IntegerField()),
                ("person_code", models.CharField(max_length=8)),
                ("seq", models.IntegerField(blank=True, null=True)),
                ("name", models.CharField(blank=True, max_length=50, null=True)),
                ("lastname", models.CharField(blank=True, max_length=40, null=True)),
                ("firstname", models.CharField(blank=True, max_length=50, null=True)),
                ("initials", models.CharField(blank=True, max_length=15, null=True)),
                ("isi_loc", models.CharField(blank=True, max_length=50, null=True)),
                (
                    "person",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="authors",
                        to="stage.person",
                    ),
                ),
            ],
            options={
                "db_table": "author",
            },
        ),
        migrations.AddField(
            model_name="affiliation",
            name="person",
            field=models.ForeignKey(
                on_delete=django.db.models.deletion.CASCADE,
                related_name="sources",
                to="stage.person",
            ),
        ),
        migrations.AddField(
            model_name="affiliation",
            name="source",
            field=models.ForeignKey(
                on_delete=django.db.models.deletion.CASCADE,
                related_name="affiliations",
                to="stage.source",
            ),
        ),
        migrations.CreateModel(
            name="AcademicRecord",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "start_year",
                    models.PositiveIntegerField(
                        blank=True,
                        null=True,
                        validators=[
                            django.core.validators.MinValueValidator(1960),
                            django.core.validators.MaxValueValidator(2099),
                        ],
                        verbose_name="start year",
                    ),
                ),
                (
                    "conferred_on",
                    models.DateField(blank=True, null=True, verbose_name="conferred on"),
                ),
                (
                    "research_topic",
                    models.CharField(
                        blank=True, max_length=80, null=True, verbose_name="research topic"
                    ),
                ),
                (
                    "put_code",
                    models.PositiveIntegerField(
                        blank=True, editable=False, null=True, verbose_name="put-code"
                    ),
                ),
                (
                    "awarded_by",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.source",
                        verbose_name="awarded by",
                    ),
                ),
                (
                    "discipline",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.fieldofstudy",
                        verbose_name="discipline",
                    ),
                ),
                (
                    "person",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="academic_records",
                        to="stage.person",
                    ),
                ),
                (
                    "qualification",
                    models.ForeignKey(
                        blank=True,
                        db_column="qualification",
                        null=True,
                        on_delete=django.db.models.deletion.DO_NOTHING,
                        to="stage.qualification",
                        verbose_name="qualification",
                    ),
                ),
            ],
            options={
                "db_table": "academic_record",
            },
        ),
        migrations.CreateModel(
            name="Referee",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("proposal_number", models.CharField(blank=True, max_length=40, null=True)),
                ("person_code", models.CharField(blank=True, max_length=8, null=True)),
                ("document_date", models.DateField(blank=True, null=True)),
                ("code", models.IntegerField(blank=True, null=True)),
                ("response", models.CharField(blank=True, max_length=12, null=True)),
                ("ic", models.BooleanField(blank=True, null=True)),
                ("email", models.BooleanField(blank=True, null=True)),
                ("due_date", models.DateField(blank=True, null=True)),
                (
                    "grade_a",
                    models.DecimalField(blank=True, decimal_places=1, max_digits=2, null=True),
                ),
                (
                    "grade_b",
                    models.DecimalField(blank=True, decimal_places=1, max_digits=2, null=True),
                ),
                ("was_email_sent", models.BooleanField(blank=True, null=True)),
                ("post", models.BooleanField(blank=True, null=True)),
                ("app_response", models.CharField(blank=True, max_length=1, null=True)),
                ("is_acknowledged", models.CharField(blank=True, max_length=1, null=True)),
                ("url", models.CharField(blank=True, max_length=100, null=True)),
                (
                    "person",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="referees",
                        to="stage.person",
                    ),
                ),
                (
                    "proposal",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.proposal",
                    ),
                ),
            ],
            options={
                "db_table": "referee",
                "unique_together": {("proposal", "person")},
            },
        ),
        migrations.CreateModel(
            name="ProposalTeam",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("proposal_number", models.CharField(blank=True, max_length=40, null=True)),
                ("person_code", models.CharField(blank=True, max_length=8, null=True)),
                ("period", models.IntegerField(blank=True, null=True)),
                (
                    "position",
                    models.IntegerField(blank=True, help_text="Position in Team", null=True),
                ),
                ("is_postdoc", models.BooleanField(blank=True, default=False, null=True)),
                (
                    "fte",
                    models.FloatField(blank=True, help_text="Full Time Equivalent", null=True),
                ),
                (
                    "person",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.person",
                    ),
                ),
                (
                    "proposal",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.proposal",
                    ),
                ),
                (
                    "role",
                    models.ForeignKey(
                        blank=True,
                        db_column="role",
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="proposal_teams",
                        to="stage.roletype",
                    ),
                ),
            ],
            options={
                "db_table": "proposal_team",
                "unique_together": {("person", "proposal", "role")},
            },
        ),
        migrations.CreateModel(
            name="ProposalPerson",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("person_code", models.CharField(blank=True, max_length=28, null=True)),
                ("proposal_number", models.CharField(blank=True, max_length=40, null=True)),
                ("portal_app_id", models.CharField(blank=True, max_length=40, null=True)),
                ("role_code", models.IntegerField(blank=True, null=True)),
                ("person_title", models.CharField(blank=True, max_length=140, null=True)),
                ("first_name", models.CharField(blank=True, max_length=80, null=True)),
                ("initials", models.CharField(blank=True, max_length=20, null=True)),
                ("other_names", models.CharField(blank=True, max_length=200, null=True)),
                ("family_name", models.CharField(blank=True, max_length=200, null=True)),
                ("label_name", models.CharField(blank=True, max_length=200, null=True)),
                ("job_title", models.CharField(blank=True, max_length=200, null=True)),
                ("department", models.TextField(blank=True, null=True)),
                ("institution", models.TextField(blank=True, null=True)),
                ("postal_address", models.TextField(blank=True, editable=False, null=True)),
                ("home_address", models.TextField(blank=True, editable=False, null=True)),
                ("city", models.CharField(blank=True, editable=False, max_length=100, null=True)),
                (
                    "postcode",
                    models.CharField(blank=True, editable=False, max_length=40, null=True),
                ),
                (
                    "country",
                    models.CharField(blank=True, editable=False, max_length=200, null=True),
                ),
                ("work_phone", models.CharField(blank=True, max_length=120, null=True)),
                ("home_phone", models.CharField(blank=True, max_length=80, null=True)),
                ("mobile_phone", models.CharField(blank=True, max_length=80, null=True)),
                ("email_address", models.CharField(blank=True, max_length=240, null=True)),
                ("phd_date", models.DateField(blank=True, null=True)),
                ("phd_years_since", models.IntegerField(blank=True, null=True)),
                ("phd_exemption_requested", models.BooleanField(blank=True, null=True)),
                ("phd_exemption_granted", models.BooleanField(blank=True, null=True)),
                ("phd_exemption_reason", models.TextField(blank=True, null=True)),
                ("proposed_institution", models.TextField(blank=True, null=True)),
                ("proposed_department", models.TextField(blank=True, null=True)),
                ("proposed_college", models.TextField(blank=True, null=True)),
                ("proposed_supervisor", models.TextField(blank=True, null=True)),
                ("proposed_supervisor_email", models.TextField(blank=True, null=True)),
                ("postdoc_positions", models.IntegerField(blank=True, null=True)),
                ("residency_status", models.CharField(blank=True, max_length=32, null=True)),
                ("residency_years", models.IntegerField(blank=True, null=True)),
                (
                    "gender",
                    stage.models.FixedCharField(
                        blank=True,
                        choices=[
                            ("D", "D"),
                            ("F", "F"),
                            ("M", "M"),
                            ("N", "N"),
                            ("X", "X"),
                            ("f", "f"),
                        ],
                        max_length=1,
                        null=True,
                    ),
                ),
                ("dobirth", models.DateField(blank=True, null=True)),
                ("degree_year", models.CharField(blank=True, max_length=16, null=True)),
                ("maori", models.BooleanField(blank=True, null=True)),
                ("ethnicity1", models.IntegerField(blank=True, null=True)),
                ("ethnicity2", models.IntegerField(blank=True, null=True)),
                ("ethnicity3", models.IntegerField(blank=True, null=True)),
                (
                    "person",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="+",
                        to="stage.person",
                    ),
                ),
                (
                    "proposal",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="+",
                        to="stage.proposal",
                    ),
                ),
                (
                    "source",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="+",
                        to="stage.source",
                    ),
                ),
            ],
            options={
                "db_table": "proposal_person",
                "unique_together": {("person", "proposal", "source", "first_name", "family_name")},
            },
        ),
        migrations.CreateModel(
            name="PersonContactNumber",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "type",
                    models.CharField(
                        blank=True,
                        choices=[
                            ("home", "Home"),
                            ("work", "Work"),
                            ("mobile", "Mobile"),
                            ("fax", "Fax"),
                            ("primary", "Primary"),
                            ("private", "Private"),
                            ("other", "Other"),
                        ],
                        max_length=20,
                        null=True,
                    ),
                ),
                ("number", models.CharField(max_length=120)),
                ("extension", models.CharField(blank=True, max_length=5, null=True)),
                (
                    "person",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="contact_numbers",
                        to="stage.person",
                    ),
                ),
            ],
            options={
                "db_table": "person_contact_number",
                "unique_together": {("person", "type", "number", "extension")},
            },
        ),
        migrations.CreateModel(
            name="FundsRequested",
            fields=[
                (
                    "id",
                    models.AutoField(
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
                            ("submitted", "submitted"),
                            ("accepted", "accepted"),
                            ("archived", "archived"),
                        ],
                        default="new",
                        max_length=100,
                        no_check_for_status=True,
                    ),
                ),
                ("period", models.IntegerField(blank=True, null=True)),
                ("year", models.CharField(blank=True, max_length=4, null=True)),
                (
                    "requested",
                    models.DecimalField(blank=True, decimal_places=2, max_digits=15, null=True),
                ),
                (
                    "proposal",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE, to="stage.proposal"
                    ),
                ),
            ],
            options={
                "db_table": "funds_requested",
                "unique_together": {("proposal", "period")},
            },
            bases=(stage.models.FundsRequestedMixin, models.Model),
        ),
        migrations.CreateModel(
            name="Coordinator",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("source_code", models.CharField(blank=True, max_length=255, null=True)),
                ("person_code", models.CharField(blank=True, max_length=255, null=True)),
                ("is_active", models.BooleanField(blank=True, null=True)),
                ("comments", models.CharField(blank=True, max_length=255, null=True)),
                (
                    "person",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="coordinators",
                        to="stage.person",
                    ),
                ),
                (
                    "role",
                    models.ForeignKey(
                        blank=True,
                        db_column="role",
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="coordinators",
                        to="stage.coordinatorrole",
                    ),
                ),
                (
                    "source",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.SET_NULL,
                        related_name="coordinators",
                        to="stage.source",
                    ),
                ),
            ],
            options={
                "db_table": "coordinator",
                "unique_together": {("role", "person", "source")},
            },
        ),
        migrations.CreateModel(
            name="ContractTeam",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("contract_number", models.CharField(blank=True, max_length=40, null=True)),
                ("period", models.IntegerField(blank=True, null=True)),
                ("contract_date", models.DateField(blank=True, null=True)),
                ("code", models.IntegerField(blank=True, null=True)),
                ("person_name", models.CharField(blank=True, max_length=255, null=True)),
                ("person_code", models.CharField(blank=True, max_length=8, null=True)),
                ("institution", models.CharField(blank=True, max_length=255, null=True)),
                ("is_postdoc", models.BooleanField(blank=True, null=True)),
                (
                    "fte",
                    models.FloatField(blank=True, help_text="Full Time Equivalent", null=True),
                ),
                ("country_name", models.CharField(blank=True, max_length=200, null=True)),
                ("notes", models.TextField(blank=True, null=True)),
                (
                    "contract",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.contract",
                    ),
                ),
                (
                    "country",
                    models.ForeignKey(
                        blank=True,
                        db_column="country",
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="contract_teams",
                        to="stage.country",
                    ),
                ),
                (
                    "person",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="contract_teams",
                        to="stage.person",
                    ),
                ),
                (
                    "role",
                    models.ForeignKey(
                        blank=True,
                        db_column="role",
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="contract_teams",
                        to="stage.roletype",
                    ),
                ),
            ],
            options={
                "db_table": "contract_team",
                "unique_together": {("contract", "contract_number", "person", "person_name")},
            },
        ),
        migrations.CreateModel(
            name="ContractReporting",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("contract_number", models.CharField(blank=True, max_length=40, null=True)),
                (
                    "report_id",
                    models.CharField(blank=True, max_length=255, null=True, unique=True),
                ),
                ("period", models.IntegerField(blank=True, null=True)),
                (
                    "type",
                    models.CharField(
                        blank=True,
                        choices=[
                            ("A", "Annual"),
                            ("E", "Exchange"),
                            ("F", "Final"),
                            ("I", "Interim"),
                            ("L", "Follow up"),
                        ],
                        help_text="Reporting Type",
                        max_length=1,
                        null=True,
                    ),
                ),
                ("due_date", models.DateField(blank=True, null=True)),
                ("reported", models.BooleanField(blank=True, null=True)),
                ("reported_date", models.DateField(blank=True, null=True)),
                ("assessed", models.BooleanField(blank=True, null=True)),
                ("assessed_date", models.DateField(blank=True, null=True)),
                ("exported", models.BooleanField(blank=True, null=True)),
                ("exported_date", models.DateField(blank=True, null=True)),
                ("date_first_remind", models.DateField(blank=True, null=True)),
                ("assessor", models.CharField(blank=True, max_length=255, null=True)),
                ("email_acknowledgement", models.CharField(blank=True, max_length=255, null=True)),
                ("is_confidential", models.BooleanField(blank=True, default=False, null=True)),
                ("is_highlighted", models.BooleanField(blank=True, default=False, null=True)),
                ("notes", models.TextField(blank=True, null=True)),
                ("notes2", models.TextField(blank=True, null=True)),
                ("duration", models.IntegerField(blank=True, null=True)),
                (
                    "contract",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.contract",
                    ),
                ),
            ],
            options={
                "db_table": "contract_reporting",
                "unique_together": {("contract", "contract_number", "period", "type", "due_date")},
            },
        ),
        migrations.CreateModel(
            name="ContractHost",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("source_code", models.CharField(blank=True, max_length=3, null=True)),
                ("coordinator_code", models.CharField(blank=True, max_length=255, null=True)),
                (
                    "grant_type",
                    models.CharField(
                        blank=True,
                        choices=[("FF", "FF"), ("PF", "PF"), ("DF", "DF"), ("IP", "IP")],
                        max_length=2,
                        null=True,
                    ),
                ),
                (
                    "coordinator",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="contract_hosts",
                        to="stage.person",
                    ),
                ),
                (
                    "source",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="hosts",
                        to="stage.source",
                    ),
                ),
            ],
            options={
                "db_table": "contract_host",
                "unique_together": {("source", "source_code", "coordinator", "coordinator_code")},
            },
        ),
        migrations.CreateModel(
            name="ContractAmount",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("year", models.PositiveSmallIntegerField()),
                ("amount", models.DecimalField(decimal_places=4, max_digits=10)),
                (
                    "contract",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="amounts",
                        to="stage.contract",
                    ),
                ),
            ],
            options={
                "db_table": "contract_amount",
                "unique_together": {("contract", "year")},
            },
        ),
        migrations.CreateModel(
            name="ContractAllocation",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("contract_number", models.CharField(blank=True, max_length=14, null=True)),
                ("period", models.IntegerField(blank=True, null=True)),
                (
                    "allocation",
                    models.DecimalField(blank=True, decimal_places=2, max_digits=15, null=True),
                ),
                ("contract_yr", models.DateField(blank=True, null=True)),
                ("financial_yr", models.DateField(blank=True, null=True)),
                ("duration", models.IntegerField(blank=True, null=True)),
                (
                    "contract",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        to="stage.contract",
                    ),
                ),
            ],
            options={
                "db_table": "contract_allocation",
                "unique_together": {("contract", "contract_number", "period")},
            },
        ),
        migrations.CreateModel(
            name="Committee",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                (
                    "role",
                    models.CharField(
                        blank=True,
                        choices=[
                            ("Chair", "Chair"),
                            ("Deputy Chair", "Deputy Chair"),
                            ("Member", "Member"),
                        ],
                        max_length=20,
                        null=True,
                    ),
                ),
                ("elected_on", models.DateField()),
                ("expires_on", models.DateField(blank=True, null=True)),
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
                (
                    "person",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE, to="stage.person"
                    ),
                ),
            ],
            options={
                "db_table": "committee",
                "unique_together": {("person", "elected_on")},
            },
        ),
        migrations.CreateModel(
            name="CollaboratorCountry",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("proposal_number", models.CharField(blank=True, max_length=40, null=True)),
                ("country_name", models.CharField(blank=True, max_length=50, null=True)),
                ("role_code", models.IntegerField(blank=True, null=True)),
                ("app_status", models.CharField(blank=True, max_length=20, null=True)),
                ("source_code", models.CharField(blank=True, max_length=3, null=True)),
                (
                    "country",
                    models.ForeignKey(
                        blank=True,
                        db_column="country",
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="+",
                        to="stage.country",
                    ),
                ),
                (
                    "proposal",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="+",
                        to="stage.proposal",
                    ),
                ),
                (
                    "source",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.SET_NULL,
                        related_name="+",
                        to="stage.source",
                    ),
                ),
            ],
            options={
                "db_table": "collaborator_country",
                "unique_together": {("proposal", "country", "source")},
            },
        ),
        migrations.CreateModel(
            name="CollaborationPartner",
            fields=[
                (
                    "id",
                    models.AutoField(
                        auto_created=True, primary_key=True, serialize=False, verbose_name="ID"
                    ),
                ),
                ("role_code", models.IntegerField(blank=True, null=True)),
                (
                    "app_status",
                    models.CharField(
                        blank=True,
                        choices=[("Archived", "Archived"), ("Released", "Released")],
                        max_length=20,
                        null=True,
                    ),
                ),
                (
                    "person",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="collaboration_partners",
                        to="stage.person",
                    ),
                ),
                (
                    "proposal",
                    models.ForeignKey(
                        blank=True,
                        null=True,
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="collaboration_partners",
                        to="stage.proposal",
                    ),
                ),
            ],
            options={
                "db_table": "collaboration_partner",
                "unique_together": {("person", "proposal")},
            },
        ),
        migrations.AlterUniqueTogether(
            name="affiliation",
            unique_together={("person", "source", "role", "start_date", "end_date")},
        ),
    ]
