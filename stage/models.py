import re

import simple_history
from django.contrib import admin
from django.contrib.auth import get_user_model
from django.core.exceptions import ValidationError
from django.core.validators import MaxValueValidator, MinValueValidator
from django.db import models
from django.utils.translation import gettext_lazy as _
from django.utils.text import slugify

# from django_fsm import FSMField
from django_fsm import FSMKeyField
from model_utils import Choices
from model_utils.fields import StatusField

# from simple_history.models import HistoricalRecords
from taggit.managers import TaggableManager
from taggit.models import GenericTaggedItemBase, TagBase, TaggedItemBase

ORCID_ID_REGEX = re.compile(r"^([X\d]{4}-?){3}[X\d]{4}$")
User = get_user_model()


def validate_orcid_id(value):
    """Sanitize and validate ORCID iD (both format and the check-sum)."""
    if not value:
        return

    if "/" in value:
        value = value.split("/")[-1]

    if not ORCID_ID_REGEX.match(value):
        raise ValidationError(
            _(
                "Invalid ORCID iD %(value)s. It should be in the form of 'xxxx-xxxx-xxxx-xxxx' where x is a digit."
            ),
            params={"value": value},
        )
    check = 0
    for n in value:
        if n == "-":
            continue
        check = (2 * check + int(10 if n == "X" else n)) % 11
    if check != 1:
        raise ValidationError(
            _("Invalid ORCID iD %(value)s checksum. Make sure you have entered correct ORCID iD."),
            params={"value": value},
        )

    return value


class FixedCharField(models.Field):
    def __init__(self, max_length, *args, **kwargs):
        self.max_length = max_length
        super().__init__(max_length=max_length, *args, **kwargs)

    def db_type(self, *args, **kwargs):
        return "char(%s)" % self.max_length


class CareerStage(models.Model):

    code = models.CharField(max_length=2, primary_key=True)
    description = models.CharField(max_length=40)
    definition = models.TextField(max_length=1000)

    def __str__(self):
        return self.description

    class Meta:
        db_table = 'stage\".\"career_stage'
        ordering = ["code"]


class ReportType(models.Model):
    code = FixedCharField(max_length=1, primary_key=True)
    description = models.CharField(max_length=255, blank=True, null=True)

    def __str__(self):
        return f"{self.code}: {self.description}"

    class Meta:
        db_table = 'stage\".\"report_type'


class RoleType(models.Model):
    code = FixedCharField(primary_key=True, max_length=2)
    name = models.CharField(max_length=255, blank=True, null=True)
    description = models.CharField(max_length=255, blank=True, null=True)

    def __str__(self):
        return f"{self.code}: {self.name}"

    class Meta:
        db_table = 'stage\".\"role_type'


class EventType(models.Model):
    code = FixedCharField(primary_key=True, max_length=3)
    description = models.CharField(max_length=255, blank=True, null=True)

    def __str__(self):
        return f"{self.code}: {self.description}"

    class Meta:
        db_table = 'stage\".\"event_type'


class ContractStatus(models.Model):
    code = FixedCharField(max_length=3, primary_key=True)
    description = models.CharField(max_length=255, blank=True, null=True)

    def __str__(self):
        return f"{self.code}: {self.description}"

    class Meta:
        db_table = 'stage\".\"contract_status'
        verbose_name_plural = "contract statuses"


class Category(models.Model):
    code = FixedCharField(max_length=3, primary_key=True)
    description = models.CharField(max_length=255, blank=True, null=True)

    def __str__(self):
        return f"{self.code}: {self.description}"

    class Meta:
        db_table = 'stage\".\"category'
        verbose_name_plural = "categories"


class Country(models.Model):
    code = FixedCharField(max_length=2, primary_key=True)
    code3 = FixedCharField(max_length=3, unique=True)
    name = models.CharField(max_length=255, blank=True, null=True)
    num = models.FloatField(blank=True, null=True)
    itu = models.CharField(max_length=255, blank=True, null=True)
    fips = models.CharField(max_length=255, blank=True, null=True)
    ioc = models.CharField(max_length=255, blank=True, null=True)
    fifa = models.CharField(max_length=255, blank=True, null=True)
    ds = models.CharField(max_length=255, blank=True, null=True)
    wmo = models.CharField(max_length=255, blank=True, null=True)
    gaul = models.FloatField(blank=True, null=True)
    marc = models.CharField(max_length=255, blank=True, null=True)
    dial = models.CharField(max_length=255, blank=True, null=True)
    independent = models.CharField(max_length=255, blank=True, null=True)

    def natural_key(self):
        return (self.code,)

    def __str__(self):
        return f"{self.code}/{self.code3}: {self.name}"

    class Meta:
        db_table = 'stage\".\"country'
        verbose_name_plural = "countries"


class VisionMatauranga(models.Model):
    code = models.CharField(max_length=3, primary_key=True)
    framework = models.CharField(max_length=255, blank=True, null=True)
    description = models.TextField(blank=True, null=True)

    def __str__(self):
        return f"{self.code}: {self.framework}"

    class Meta:
        db_table = 'stage\".\"vision_matauranga'
        verbose_name = "Vision Mātauranga"


class Seo(models.Model):
    code = models.CharField(unique=True, max_length=255)
    description = models.CharField(max_length=150, blank=True, null=True)
    source = models.CharField(max_length=255, blank=True, null=True)

    def __str__(self):
        return f"{self.code}: {self.description}"

    class Meta:
        db_table = 'stage\".\"socio_economic_objective'
        verbose_name = "SEO"
        verbose_name_plural = "SEOs"


class TypeOfActivity(models.Model):
    code = models.CharField(unique=True, max_length=255)
    description = models.CharField(max_length=255, blank=True, null=True)
    source = models.CharField(max_length=255, blank=True, null=True)

    def __str__(self):
        return f"{self.code}: {self.description}"

    class Meta:
        db_table = 'stage\".\"type_of_activity'
        verbose_name_plural = "type of activities"


class Iwi(models.Model):

    code = models.CharField(max_length=255)
    description = models.CharField(max_length=255, blank=True, null=True)

    class Meta:
        db_table = 'stage\".\"iwi'


class PersonIwi(models.Model):
    person = models.ForeignKey("Person", on_delete=models.CASCADE)
    iwi = models.ForeignKey(Iwi, on_delete=models.CASCADE)
    rank = models.IntegerField(null=True, blank=True, default=True)
    last_change = models.DateTimeField(null=True, blank=True, default=True)
    who = models.CharField(max_length=255, blank=True, null=True, default=True)

    class Meta:
        # auto_created = True
        db_table = 'stage\".\"person_iwi'


class PersonRcc(models.Model):
    person = models.ForeignKey("Person", on_delete=models.CASCADE)
    rcc = models.ForeignKey("Rcc", on_delete=models.CASCADE, verbose_name="RCC")

    class Meta:
        # auto_created = True
        db_table = 'stage\".\"person_rcc'
        unique_together = (("person", "rcc"),)
        verbose_name = "person RCC"
        verbose_name_plural = "person RCCs"


class PersonFor(models.Model):
    person = models.ForeignKey("Person", on_delete=models.CASCADE)
    code = models.ForeignKey(
        "FieldOfResearch", db_column="code", on_delete=models.CASCADE, verbose_name="FOR"
    )

    def __str__(self):
        return self.code_id

    class Meta:
        # auto_created = True
        db_table = 'stage\".\"person_for'
        unique_together = (("person", "code"),)
        verbose_name = "person FOR"
        verbose_name_plural = "person FORs"


class PersonEthnicity(models.Model):
    person = models.ForeignKey("Person", on_delete=models.CASCADE)
    ethnicity = models.ForeignKey("Ethnicity", on_delete=models.CASCADE, db_column="ethnicity")
    rank = models.IntegerField(null=True, blank=True, default=None)
    last_change = models.DateTimeField(null=True, blank=True, default=None)
    who = models.CharField(max_length=255, blank=True, null=True, default=None)

    class Meta:
        # auto_created = True
        db_table = 'stage\".\"person_ethnicity'
        unique_together = (("person", "ethnicity"),)


class PersonCareerStage(models.Model):
    person = models.ForeignKey("Person", on_delete=models.CASCADE)
    career_stage = models.ForeignKey(
        CareerStage,
        on_delete=models.CASCADE,
        verbose_name="career stage",
        db_column="career_stage",
    )
    year_achieved = models.PositiveSmallIntegerField(
        "year achieved",
        null=True,
        blank=True,
        validators=[MinValueValidator(1900), MaxValueValidator(2100)],
        help_text="Year that you first attained the career stage",
    )

    class Meta:
        db_table = 'stage\".\"person_career_stage'


class Qualification(models.Model):
    code = FixedCharField(max_length=2, primary_key=True)
    description = models.CharField(max_length=100)
    definition = models.TextField(max_length=100, null=True, blank=True)
    is_nzqf = models.BooleanField(
        _("the New Zealand Qualifications Framework Qualification level"),
        default=True,
    )

    def __str__(self):
        return self.description or self.code

    class Meta:
        db_table = 'stage\".\"qualification'
        ordering = ["definition"]


class FieldOfResearch(models.Model):
    code = models.CharField(max_length=6, primary_key=True, verbose_name="field")
    version = models.CharField(max_length=10, blank=True, null=True)
    description = models.CharField(max_length=200, blank=True, null=True)
    definition = models.CharField(max_length=260, null=True, blank=True)
    division = models.CharField(max_length=4)
    division_description = models.CharField(max_length=100, blank=True, null=True)
    group = models.CharField(max_length=2)
    group_description = models.CharField(max_length=100, blank=True, null=True)
    rcc_code = models.CharField(max_length=8, null=True, blank=True, db_column="rcc")
    rcc = models.OneToOneField(
        "Rcc", on_delete=models.CASCADE, verbose_name="RCC", null=True, blank=True
    )
    source = models.CharField(max_length=255, blank=True, null=True)
    is_active = models.BooleanField(default=True)

    def __str__(self):
        return self.description or self.code

    class Meta:
        db_table = 'stage\".\"field_of_research'
        verbose_name_plural = _("fields of research")


class FieldOfStudy(models.Model):
    code = FixedCharField(max_length=6, primary_key=True, verbose_name=_("code"))
    description = models.CharField(_("description"), max_length=100)
    division = FixedCharField(max_length=4)
    division_description = models.CharField(max_length=100)
    group = FixedCharField(max_length=2)
    group_description = models.CharField(max_length=100)
    definition = models.CharField(max_length=200, null=True, blank=True)
    source = models.CharField(max_length=255, blank=True, null=True)

    def __str__(self):
        return self.description

    class Meta:
        db_table = 'stage\".\"field_of_study'
        ordering = ["description"]
        verbose_name_plural = _("fields of study")


class AcademicRecord(models.Model):
    person = models.ForeignKey("Person", related_name="academic_records", on_delete=models.CASCADE)
    start_year = models.PositiveIntegerField(
        _("start year"),
        validators=[MinValueValidator(1960), MaxValueValidator(2099)],
        null=True,
        blank=True,
    )
    qualification = models.ForeignKey(
        Qualification,
        null=True,
        blank=True,
        on_delete=models.CASCADE,
        verbose_name=_("qualification"),
        db_column="qualification",
    )
    conferred_on = models.DateField(_("conferred on"), null=True, blank=True)
    discipline = models.ForeignKey(
        FieldOfStudy, on_delete=models.CASCADE, null=True, blank=True, verbose_name=_("discipline")
    )
    awarded_by = models.ForeignKey(
        "Source", on_delete=models.CASCADE, verbose_name=_("awarded by")
    )
    research_topic = models.CharField(_("research topic"), max_length=80, null=True, blank=True)
    put_code = models.PositiveIntegerField(_("put-code"), null=True, blank=True, editable=False)

    class Meta:
        db_table = 'stage\".\"academic_record'


class Award(models.Model):
    name = models.CharField(_("prestigious prize or medal"), max_length=100)

    def __str__(self):
        return self.name

    class Meta:
        db_table = 'stage\".\"award'


class Recognition(models.Model):
    person = models.ForeignKey("Person", related_name="recognitions", on_delete=models.CASCADE)
    recognized_in = models.PositiveSmallIntegerField(
        _("year of recognition"), null=True, blank=True
    )
    award = models.ForeignKey(Award, on_delete=models.CASCADE, verbose_name=_("award"))
    awarded_by = models.ForeignKey(
        "Source", on_delete=models.CASCADE, verbose_name=_("awarded by")
    )
    amount = models.DecimalField(
        max_digits=9, decimal_places=2, null=True, blank=True, verbose_name=_("amount")
    )
    currency = models.CharField(_("Currency code"), null=True, blank=True, max_length=3)
    put_code = models.PositiveIntegerField(null=True, blank=True, editable=False)

    def __str__(self):
        return self.award.name

    class Meta:
        db_table = 'stage\".\"recognition'


class Source(models.Model):
    code = FixedCharField(unique=True, max_length=3)
    is_active = models.BooleanField()
    institution = models.CharField(max_length=255, blank=True, null=True)
    legal_name = models.CharField(max_length=255, blank=True, null=True)
    alt_name = models.CharField(max_length=100, blank=True, null=True)
    grid = models.CharField(max_length=15, blank=True, null=True)
    ror = models.CharField(max_length=25, blank=True, null=True)
    gst = models.CharField(max_length=11, blank=True, null=True)
    nzbn = models.CharField(max_length=13, blank=True, null=True)
    charities_registration = models.CharField(max_length=7, blank=True, null=True)
    coordinator = models.ForeignKey(
        "Person",
        on_delete=models.CASCADE,
        blank=True,
        null=True,
        related_name="coordinator_for_sources",
    )
    coordinator_code = models.CharField(max_length=8, blank=True, null=True)
    nz_ris_type = models.CharField(max_length=4, blank=True, null=True)
    address = models.TextField(blank=True, null=True)
    city = models.CharField(max_length=255, blank=True, null=True)
    country = models.ForeignKey(
        Country,
        db_column="country",
        on_delete=models.CASCADE,
        blank=True,
        null=True,
        related_name="+",
    )
    website = models.CharField(max_length=255, blank=True, null=True)
    description = models.TextField(blank=True, null=True)
    notes = models.TextField(blank=True, null=True)
    last_registration = models.IntegerField(blank=True, null=True)
    generate_from = models.IntegerField(blank=True, null=True)
    generate_to = models.IntegerField(blank=True, null=True)
    contract_no = models.IntegerField(blank=True, null=True)
    c_year = models.IntegerField(blank=True, null=True)
    sector = models.CharField(max_length=50, blank=True, null=True)
    provider_type = models.CharField(max_length=50, blank=True, null=True)

    def __str__(self):
        return f"{self.code}: {self.institution or self.legal_name}"

    class Meta:
        db_table = 'stage\".\"source'


class SourceRor(models.Model):
    notes = models.TextField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = 'stage\".\"source_ror'


class PersonIdentifierType(models.Model):
    code = models.CharField(max_length=2, null=True, blank=True)
    description = models.CharField(max_length=40)
    definition = models.TextField(max_length=200, null=True, blank=True)

    def __str__(self):
        return self.description

    class Meta:
        db_table = 'stage\".\"person_identifier_type'
        ordering = ["description"]
        unique_together = (("code", "description"),)


class PersonIdentifier(models.Model):
    person = models.ForeignKey(
        "Person",
        on_delete=models.CASCADE,
    )
    code = models.ForeignKey(
        PersonIdentifierType, on_delete=models.CASCADE, verbose_name=_("type")
    )
    value = models.CharField(_("value"), max_length=100)
    put_code = models.PositiveIntegerField(_("put-code"), null=True, blank=True, editable=False)

    class Meta:
        db_table = 'stage\".\"person_identifier'

    def clean(self, *args, **kwargs):
        super().clean(*args, **kwargs)
        if self.code_id:
            if self.code.code == "02":
                validate_orcid_id(self.value)
            elif self.code.code == "03":
                v = self.value
                if len(v) < 16:
                    raise ValidationError(
                        _("ISNI value %(value)s should be at least 16 characters long."),
                        params={"value": v},
                    )
                v = v[-16:].upper()
                if not re.match(r"\d{15}[\dX]", v):
                    raise ValidationError(
                        _(
                            "ISNI value %(value)s pattern in not valid. "
                            "It should contain digits or 'X' as the final character."
                        ),
                        params={"value": v},
                    )
                if sum(int(c) for c in v[:15]) % 11 != (10 if v[-1] == "X" else int(v[-1])):
                    raise ValidationError(
                        _("ISNI value %(value)s checksum does not match the given control value."),
                        params={"value": v},
                    )

    def __str__(self):
        return f"{self.code} / {self.value}"


# class PersonIdentifierPattern(models.Model):
#     person_identifier_type = models.ForeignKey(PersonIdentifierType, on_delete=models.CASCADE)
#     pattern = models.CharField(max_length=100)

#     class Meta:
#         db_table = 'stage\".\"person_identifier_pattern'


class Affiliation(models.Model):
    person = models.ForeignKey("Person", on_delete=models.CASCADE, related_name="sources")
    person_code = models.CharField(max_length=8, blank=True, null=True)
    source = models.ForeignKey(Source, on_delete=models.CASCADE, related_name="affiliations")
    institution = models.CharField(max_length=255, blank=True, null=True)
    # job_title = models.TextField(blank=True, null=True)
    role = models.CharField(
        max_length=200, blank=True, null=True, verbose_name="Position/Job Title"
    )
    start_date = models.DateField(blank=True, null=True)
    end_date = models.DateField(blank=True, null=True)
    department = models.CharField(max_length=120, blank=True, null=True)

    class Meta:
        db_table = 'stage\".\"affiliation'
        unique_together = (("person", "source", "role", "start_date", "end_date"),)


class Person(models.Model):
    # person = models.CharField(max_length=8 )
    code = models.CharField(max_length=8, unique=True)
    orcid = models.CharField(max_length=20, blank=True, null=True)
    activity = models.CharField(
        max_length=2, blank=True, null=True, choices=Choices("CE", "CO", "CP", "CU", "CW")
    )
    title = models.CharField(
        max_length=35,
        blank=True,
        null=True,
        choices=Choices(
            "Adjunct Professor",
            "Assistant Professor",
            "Associate Professor",
            "Assoc Professor",
            "Dame",
            "Dipl Geol",
            "Distinguished Professor",
            "Distinguished Professor Emeritus",
            "Doctor",
            "Dr",
            "Emeritus Professor",
            "Emeritus Professor Sir",
            "E. Professor",
            "First Lieutenant",
            "Hon.",
            "Honorary Professor",
            "Lafaitele",
            "Lord",
            "Mayor",
            "Miss",
            "Monsieur",
            "Mr",
            "Mrs",
            "Ms",
            "Msc",
            "Mx",
            "Pro",
            "Prof",
            "Prof. Dr.",
            "Professor",
            "Professor Dame",
            "Professor Doctor",
            "Professor Dr",
            "Professor Dr Dr",
            "Professor Emerita",
            "Professor Emeritus",
            "Professor Sir",
            "Reverend",
            "Romain",
            "Rt Hon",
            "Rt Hon Sir",
            "Sir",
            "The Hon",
        ),
    )
    initials = models.CharField(max_length=15, blank=True, null=True)
    firstname = models.CharField(max_length=30, blank=True, null=True)
    lastname = models.CharField(max_length=50, blank=True, null=True)
    salutation = models.CharField(max_length=100, blank=True, null=True)
    other_names = models.CharField(max_length=200, blank=True, null=True)
    friendly_name = models.CharField(max_length=50, blank=True, null=True)
    label_name = models.CharField(max_length=120, blank=True, null=True)

    source = models.ForeignKey(
        Source, on_delete=models.CASCADE, blank=True, null=True, related_name="people"
    )
    source_code = models.CharField(max_length=3, blank=True, null=True)
    institution = models.CharField(max_length=120, blank=True, null=True)
    department = models.CharField(max_length=120, blank=True, null=True)
    position = models.CharField(max_length=80, blank=True, null=True)

    address = models.TextField(blank=True, null=True, editable=False)
    delivery = models.TextField(blank=True, null=True, editable=False)
    postal_address = models.TextField(blank=True, null=True, editable=False)
    home_address = models.TextField(blank=True, null=True, editable=False)
    city = models.CharField(max_length=100, blank=True, null=True, editable=False)
    country_name = models.CharField(max_length=200, blank=True, null=True, editable=False)
    country = models.ForeignKey(
        Country,
        db_column="country",
        on_delete=models.CASCADE,
        blank=True,
        null=True,
        related_name="+",
        editable=False,
    )
    postcode = models.CharField(max_length=40, blank=True, null=True, editable=False)

    phone = models.CharField(max_length=20, blank=True, null=True, editable=False)
    fax = models.CharField(max_length=20, blank=True, null=True, editable=False)
    phone_pvt = models.CharField(max_length=20, blank=True, null=True, editable=False)
    work_phone = models.CharField(max_length=120, blank=True, null=True, editable=False)
    extension = models.CharField(max_length=5, blank=True, null=True, editable=False)
    home_phone = models.CharField(max_length=80, blank=True, null=True, editable=False)
    mobile_phone = models.CharField(max_length=80, blank=True, null=True, editable=False)

    email = models.CharField(max_length=60, blank=True, null=True)
    active = models.BooleanField()
    notes = models.TextField(blank=True, null=True)
    publish = models.BooleanField()
    rcc_comment = models.TextField(blank=True, null=True, verbose_name="RCC comments")

    gender = models.CharField(max_length=1, blank=True, null=True)
    date_of_birth = models.DateField(null=True, blank=True)
    maori_descent = models.BooleanField(null=True, blank=True)
    year_hipd = models.IntegerField(blank=True, null=True)
    year_hipd_since = models.IntegerField(blank=True, null=True)
    marsden_newsletter = models.BooleanField(null=True, blank=True)
    year_added = models.IntegerField(blank=True, null=True)
    use_when = models.CharField(max_length=20, blank=True, null=True)
    url = models.CharField(max_length=150, blank=True, null=True)
    date_added = models.DateField(blank=True, null=True)
    date_changed = models.DateField(blank=True, null=True)
    ref_update_request = models.BooleanField(null=True, blank=True)
    date_update_request = models.DateField(blank=True, null=True)
    rccs = models.ManyToManyField("Rcc", through=PersonRcc, verbose_name="RCCs")
    fors = models.ManyToManyField("FieldOfResearch", through=PersonFor, verbose_name="FORs")
    ethnicities = models.ManyToManyField("Ethnicity", through=PersonEthnicity)
    iwies = models.ManyToManyField(Iwi, through=PersonIwi)

    phd_date = models.DateField(blank=True, null=True)
    phd_years_since = models.IntegerField(blank=True, null=True)
    phd_exemption_requested = models.BooleanField(blank=True, null=True, default=False)
    phd_exemption_granted = models.BooleanField(blank=True, null=True, default=False)
    phd_exemption_reason = models.TextField(blank=True, null=True)

    residency_status = models.CharField(max_length=32, blank=True, null=True)
    residency_years = models.IntegerField(blank=True, null=True)
    degree_year = models.CharField(max_length=16, blank=True, null=True)

    external_ids = models.ManyToManyField(
        PersonIdentifierType,
        blank=True,
        through="PersonIdentifier",
        verbose_name=_("external IDs"),
    )
    career_stages = models.ManyToManyField(
        CareerStage, blank=True, through="PersonCareerStage", verbose_name=_("career stages")
    )
    affiliations = models.ManyToManyField(Source, blank=True, through="Affiliation")
    source_db = models.CharField(max_length=30, null=True, blank=True)

    def __str__(self):
        return f"{self.code}: {self.firstname} {self.lastname}"

    class Meta:
        db_table = 'stage\".\"person'


class PersonAddress(models.Model):

    person = models.ForeignKey(Person, on_delete=models.CASCADE, related_name="addresses")
    source = models.ForeignKey(
        Source, on_delete=models.SET_NULL, related_name="person_addresses", null=True, blank=True
    )
    type = models.CharField(
        choices=Choices(
            ("home", "Home"),
            ("delivery", "Delivery"),
            ("postal", "Postal"),
            ("primary", "Primary"),
            ("work", "Work"),
            ("other", "Other"),
        ),
        max_length=20,
        blank=True,
        null=True,
    )
    lines = models.TextField("Address lines", blank=True, null=True)
    city = models.CharField(max_length=100, blank=True, null=True)
    country_name = models.CharField(max_length=200, blank=True, null=True)
    country = models.ForeignKey(
        Country,
        db_column="country",
        on_delete=models.CASCADE,
        blank=True,
        null=True,
        related_name="+",
    )
    postcode = models.CharField(max_length=40, blank=True, null=True)

    def __str__(self):
        return f"{self.type} address"

    class Meta:
        db_table = 'stage\".\"person_address'


class PersonContactNumber(models.Model):
    person = models.ForeignKey(Person, on_delete=models.CASCADE, related_name="contact_numbers")
    type = models.CharField(
        choices=Choices(
            ("home", "Home"),
            ("work", "Work"),
            ("mobile", "Mobile"),
            ("fax", "Fax"),
            ("primary", "Primary"),
            ("private", "Private"),
            ("other", "Other"),
        ),
        max_length=20,
        blank=True,
        null=True,
    )
    number = models.CharField(max_length=120)
    extension = models.CharField(max_length=5, blank=True, null=True)

    def __str__(self):
        value = f"{self.type}: {self.number}"
        if self.extension:
            value += f" ({self.extension})"
        return value

    class Meta:
        db_table = 'stage\".\"person_contact_number'
        unique_together = (("person", "type", "number", "extension"),)


class Author(models.Model):
    #  recno = models.AutoField(primary_key=True)
    pid = models.IntegerField()
    person_code = models.CharField(max_length=8)
    person = models.ForeignKey(
        Person, blank=True, null=True, on_delete=models.CASCADE, related_name="authors"
    )
    seq = models.IntegerField(blank=True, null=True)
    name = models.CharField(max_length=50, blank=True, null=True)
    lastname = models.CharField(max_length=40, blank=True, null=True)
    firstname = models.CharField(max_length=50, blank=True, null=True)
    initials = models.CharField(max_length=15, blank=True, null=True)
    isi_loc = models.CharField(max_length=50, blank=True, null=True)

    class Meta:
        db_table = 'stage\".\"author'


class PersonEmailAddress(models.Model):

    person = models.ForeignKey(Person, on_delete=models.CASCADE, related_name="emails")
    email = models.EmailField(help_text="Email Address", unique=True)
    primary = models.BooleanField(default=False)
    source = models.ForeignKey(
        Source,
        on_delete=models.SET_NULL,
        blank=True,
        null=True,
        related_name="person_email_addressees",
    )

    def __str__(self):
        return self.email

    class Meta:
        db_table = 'stage\".\"person_email_address'
        # unique_together = (("person", "email", "source"),)


class Rcc(models.Model):
    rcc = models.CharField(max_length=8)
    description = models.CharField(max_length=80, blank=True, null=True)
    source = models.CharField(max_length=255, blank=True, null=True)
    code = models.CharField(max_length=255, blank=True, null=True)

    def __str__(self):
        return f"{self.rcc}: {self.description}"

    class Meta:
        db_table = 'stage\".\"rcc'
        verbose_name = "RCC"
        verbose_name_plural = "RCCs"


class Ethnicity(models.Model):
    code = FixedCharField(max_length=2, primary_key=True)
    group = models.CharField(max_length=50, blank=True, null=True)

    def __str__(self):
        return f"{self.code}: {self.group}"

    class Meta:
        verbose_name_plural = "ethnicities"
        db_table = 'stage\".\"ethnicity'


class FundType(models.Model):
    category = models.CharField(max_length=2, blank=True, null=True)
    grant = models.CharField(max_length=255, blank=True, null=True)

    def __str__(self):
        return f"{self.category}/{self.grant}"

    class Meta:
        unique_together = (("category", "grant"),)
        db_table = 'stage\".\"fund_type'


class Fund(models.Model):
    code = FixedCharField(unique=True, max_length=2, blank=True, null=True)
    code3 = models.CharField(max_length=255, blank=True, null=True)
    description = models.CharField(max_length=255, blank=True, null=True)
    cost_centre = models.IntegerField(blank=True, null=True)
    catalyst_cost_centre = models.IntegerField(blank=True, null=True)
    is_active = models.BooleanField(default=True)

    def __str__(self):
        return f"{self.code}: {self.description}"

    def natural_key(self):
        return (self.code,)

    class Meta:
        db_table = 'stage\".\"fund'


class Panellist(models.Model):
    # panel = models.CharField(max_length=3, blank=True, null=True)
    panel = models.ForeignKey("Panel", on_delete=models.CASCADE, related_name="+")
    # person = models.CharField(max_length=8, blank=True, null=True)
    person = models.ForeignKey(Person, on_delete=models.CASCADE, related_name="+")
    role = models.CharField(
        max_length=20,
        blank=True,
        null=True,
        choices=Choices(
            "Co-convenor", "Chair", "Convenor", "Co-Convenor", "Panellist", "Committee"
        ),
    )
    elected_on = models.DateField(blank=True, null=True)
    expires_on = models.DateField(blank=True, null=True)
    is_active = models.BooleanField()
    # fund = models.CharField(max_length=2, blank=True, null=True)
    fund = models.ForeignKey(Fund, on_delete=models.CASCADE, blank=True, null=True)
    fund_type = models.CharField(max_length=255, blank=True, null=True)

    def __str__(self):
        return f"{self.role}: {self.person}"

    class Meta:
        db_table = 'stage\".\"panellist'
        unique_together = (("panel", "person", "elected_on", "expires_on"),)


class Panel(models.Model):

    STATUS = Choices("new", "draft", "preliminary", "active", "archived")
    state = StatusField()

    code = models.CharField(max_length=3, blank=True, null=True)
    description = models.CharField(max_length=255, blank=True, null=True)
    fund = models.ForeignKey(Fund, on_delete=models.CASCADE, blank=True, null=True)
    panellista = models.ManyToManyField(Person, through=Panellist, related_name="panels")

    @property
    @admin.display(
        boolean=True,
        ordering="state",
        description="Is active?",
    )
    def is_active(self):
        return self.state and self.state == "active"

    def __str__(self):
        return f"{self.code}: {self.description}"

    class Meta:
        db_table = 'stage\".\"panel'


# class Panel_Proposal(models.Model):

#     class Meta:
#         db_table = "stage\".\"panel"


class Keyword(TagBase):
    class Meta:
        verbose_name = "Keyword"
        verbose_name_plural = "Keywords"
        db_table = 'stage\".\"keyword'


class KeywordedItem(GenericTaggedItemBase, TaggedItemBase):

    tag = models.ForeignKey(
        Keyword,
        on_delete=models.CASCADE,
        related_name="%(app_label)s_%(class)s_items",
    )

    class Meta:
        verbose_name = "keyworded item"
        verbose_name_plural = "keyworded items"
        db_table = 'stage\".\"keyworded_item'


class ProposalVisionMatauranga(models.Model):

    number = models.CharField("proposal number", max_length=40)
    proposal = models.ForeignKey("Proposal", on_delete=models.CASCADE, blank=True, null=True)
    code = models.ForeignKey(
        VisionMatauranga, on_delete=models.CASCADE, db_column="code"
    )
    share = models.PositiveSmallIntegerField(null=True, blank=True)

    class Meta:
        # verbose_name = ""
        # verbose_name_plural = ""
        db_table = 'stage\".\"proposal_vm'
        # auto_created = True
        unique_together = (("proposal", "code"),)


class ProposalVisionMataurangaNotes(models.Model):

    number = models.CharField("proposal number", max_length=40)
    proposal = models.OneToOneField("Proposal", on_delete=models.CASCADE, blank=True, null=True)
    not_applicable = models.BooleanField(default=False)
    notes = models.TextField(null=True, blank=True)

    class Meta:
        db_table = 'stage\".\"proposal_vm_notes'


class ProposalMixin:
    STATUS = Choices(
        "new", "draft", "preliminary", "submitted", "accepted", "released", "archived"
    )
    DECISIONS = Choices(
        "B&B",
        "BMS",
        "CMP",
        "EEB",
        "EHB",
        "EIS",
        "ESA",
        "HUM",
        "Int",
        "LFS",
        "MFC",
        "MIS",
        "No",
        "PCB",
        "PSE",
        "SOC",
        "Yes",
    )


class ProposalRcc(models.Model):

    proposal = models.ForeignKey("Proposal", on_delete=models.CASCADE)
    rcc = models.ForeignKey(Rcc, on_delete=models.CASCADE, verbose_name="RCC")
    share = models.PositiveSmallIntegerField(default=True, null=True, blank=True)

    class Meta:
        # auto_created = True
        db_table = 'stage\".\"proposal_rcc'
        unique_together = (("proposal", "rcc"),)
        verbose_name = "proposal RCC"
        verbose_name_plural = "proposal RCCs"


class ProposalFor(models.Model):

    proposal = models.ForeignKey("Proposal", on_delete=models.CASCADE)
    code = models.ForeignKey(
        FieldOfResearch, on_delete=models.CASCADE, db_column="code", verbose_name="FOR"
    )
    share = models.PositiveSmallIntegerField(default=True, null=True, blank=True)

    def __str__(self):
        return self.code_id

    class Meta:
        # auto_created = True
        db_table = 'stage\".\"proposal_for'
        unique_together = (("proposal", "code"),)
        verbose_name = "proposal FOR"
        verbose_name_plural = "proposal FORs"


class ProposalToa(models.Model):

    proposal = models.ForeignKey("Proposal", on_delete=models.CASCADE)
    toa = models.ForeignKey(TypeOfActivity, on_delete=models.CASCADE, verbose_name="TOA")
    share = models.PositiveSmallIntegerField(default=True, null=True, blank=True)

    class Meta:
        # auto_created = True
        db_table = 'stage\".\"proposal_toa'
        unique_together = (("proposal", "toa"),)
        verbose_name_plural = "proposl TOAes"
        verbose_name = "proposl TOA"


class ProposalSeo(models.Model):

    proposal = models.ForeignKey("Proposal", on_delete=models.CASCADE)
    seo = models.ForeignKey(Seo, on_delete=models.CASCADE, verbose_name="SEO")
    share = models.PositiveSmallIntegerField(default=True, null=True, blank=True)

    class Meta:
        # auto_created = True
        db_table = 'stage\".\"proposal_seo'
        unique_together = (("proposal", "seo"),)
        verbose_name = "proposal SEO"
        verbose_name_plural = "proposal SEOs"


# class ProposalKeyword(ProposalMixin, models.Model):
#     proposal = models.ForeignKey("Proposal", on_delete=models.CASCADE)
#     keyword = models.ForeignKey(Keyword, on_delete=models.CASCADE)

#     class Meta:
#         db_table = 'stage\".\"proposal_keyword'
#         unique_together = (("proposal", "keyword"),)


class Proposal(ProposalMixin, models.Model):

    state = StatusField(choices_name="STATUS")
    number = models.CharField(unique=True, max_length=40)
    is_preliminary = models.BooleanField(null=True, blank=True, default=False)
    portal_number = models.CharField(
        max_length=10, blank=True, null=True, verbose_name="Portal proposal ID"
    )
    source = models.ForeignKey(
        Source, on_delete=models.CASCADE, related_name="proposals", null=True, blank=True
    )
    source_code = models.CharField(max_length=3, blank=True, null=True)
    year = models.CharField(max_length=4)

    principal = models.ForeignKey(
        Person, on_delete=models.CASCADE, null=True, blank=True, related_name="principal_for"
    )
    principal_code = models.CharField(max_length=8, blank=True, null=True)
    coordinator = models.ForeignKey(
        Person, on_delete=models.CASCADE, null=True, blank=True, related_name="coordinator_for"
    )
    coordinator_code = models.CharField(max_length=8, blank=True, null=True)

    # project = models.TextField(blank=True, null=True)
    project_title = models.CharField(max_length=500, blank=True, null=True)

    decision = StatusField(blank=True, null=True, choices_name="DECISIONS")
    active = models.BooleanField()
    panels = models.ManyToManyField(
        Panel, blank=True, db_table='stage\".\"panel_proposal', related_name="proposals"
    )
    panel_list = models.CharField(max_length=30, blank=True, null=True)

    funds_requested = models.DecimalField(max_digits=15, decimal_places=2, blank=True, null=True)
    notes = models.TextField(blank=True, null=True)
    # rcc = models.FloatField(blank=True, null=True)
    rccs = models.ManyToManyField(
        Rcc, blank=True, through=ProposalRcc, related_name="proposals", verbose_name="RCCs"
    )
    fors = models.ManyToManyField(
        FieldOfResearch,
        blank=True,
        through=ProposalFor,
        related_name="proposals",
        verbose_name="FORs",
    )
    seos = models.ManyToManyField(
        Seo, blank=True, through=ProposalSeo, related_name="proposals", verbose_name="SEOs"
    )
    toas = models.ManyToManyField(
        TypeOfActivity,
        blank=True,
        through=ProposalToa,
        related_name="proposals",
        verbose_name="TOAes",
    )
    category = models.CharField(max_length=2, blank=True, null=True)
    # keywords = models.CharField(max_length=255, blank=True, null=True)
    # keywords = TaggableManager(verbose_name="Keywords", through=KeywordedItem, blank=True, related_name="proposals")
    keywords = models.ManyToManyField(
        Keyword,
        verbose_name="Keywords",
        db_table='stage\".\"proposal_keyword',
        related_name="proposals",
    )
    keyword_list = models.CharField(max_length=255, blank=True, null=True)
    seo_keyword_list = models.CharField(max_length=800, blank=True, null=True)
    seo_keywords = models.ManyToManyField(
        Keyword,
        verbose_name="SEO Keywords",
        db_table='stage\".\"proposal_seo_keyword',
        related_name="+",
    )
    fund = models.ForeignKey(Fund, on_delete=models.CASCADE, blank=True, null=True)

    summary = models.TextField(blank=True, null=True)
    abstract = models.TextField(blank=True, null=True)

    # quartile = models.CharField(max_length=50, blank=True, null=True)
    vms = models.ManyToManyField(
        VisionMatauranga,
        blank=True,
        through=ProposalVisionMatauranga,
        related_name="proposals",
    )
    # from "ar_additional_app_info_preliminary":
    pi_title = models.CharField(
        max_length=255,
        null=True,
        blank=True,
        choices=Choices("Professor", "Dr", "Associate Professor"),
    )

    part_time = models.BooleanField(null=True, blank=True)
    return_to_nz = models.BooleanField(null=True, blank=True)
    is_employed = models.BooleanField(null=True, blank=True)
    long_list = models.BooleanField(null=True, blank=True)
    interview_list = models.BooleanField(null=True, blank=True)
    fellows_list = models.BooleanField(null=True, blank=True)
    is_phd_exempt = models.BooleanField(null=True, blank=True)

    # From "ie-comments".ar_proposals:
    fund_period = models.IntegerField(blank=True, null=True)
    duration = models.DurationField(null=True, blank=True)
    catalyst_stream = models.CharField(max_length=10, null=True, blank=True)
    start_date = models.DateField(blank=True, null=True)
    # title = models.CharField(max_length=300, blank=True, null=True)
    fund_type = models.CharField(max_length=10, null=True, blank=True)
    source_db = models.CharField(max_length=30, null=True, blank=True)

    def __str__(self):
        return f"{self.number}: {self.project_title}"

    class Meta:
        db_table = 'stage\".\"proposal'


simple_history.register(
    ProposalRcc, inherit=True, table_name='stage\".\"proposal_rcc_history', bases=[models.Model]
)

simple_history.register(
    Proposal, inherit=True, table_name='stage\".\"proposal_history', bases=[ProposalMixin, models.Model]
)

simple_history.register(
    Proposal.panels.through,
    inherit=True,
    table_name='stage\".\"panel_proposal_history',
    bases=[models.Model],
)


class ProposalTeam(models.Model):
    proposal_number = models.CharField(max_length=40, blank=True, null=True)
    proposal = models.ForeignKey(Proposal, on_delete=models.CASCADE, blank=True, null=True)
    person_code = models.CharField(max_length=8, blank=True, null=True)
    person = models.ForeignKey(Person, on_delete=models.CASCADE, blank=True, null=True)
    period = models.IntegerField(blank=True, null=True)
    position = models.IntegerField(blank=True, null=True, help_text="Position in Team")
    role = models.ForeignKey(
        RoleType,
        on_delete=models.CASCADE,
        related_name="proposal_teams",
        null=True,
        blank=True,
        db_column="role",
    )
    is_postdoc = models.BooleanField(default=False, blank=True, null=True)
    fte = models.FloatField(blank=True, null=True, help_text="Full Time Equivalent")

    def __str__(self):
        return str(self.person)

    class Meta:
        db_table = 'stage\".\"proposal_team'
        unique_together = (("person", "proposal", "role"),)


simple_history.register(
    ProposalTeam,
    inherit=True,
    table_name='stage\".\"proposal_team_history',
    bases=[models.Model],
)


class FundsRequestedMixin:
    STATUS = Choices("new", "draft", "preliminary", "submitted", "accepted", "archived")


class FundsRequested(FundsRequestedMixin, models.Model):
    # proposal = models.CharField(max_length=10, blank=True, null=True)
    state = StatusField(choices_name="STATUS", default="new")
    proposal = models.ForeignKey(Proposal, on_delete=models.CASCADE)
    period = models.IntegerField(blank=True, null=True)
    year = models.CharField(max_length=4, blank=True, null=True)
    requested = models.DecimalField(max_digits=15, decimal_places=2, blank=True, null=True)

    def __str__(self):
        return f"{self.year}/{self.period}: {self.requested}"

    class Meta:
        db_table = 'stage\".\"funds_requested'
        unique_together = (("proposal", "period"),)


simple_history.register(
    FundsRequested,
    inherit=True,
    table_name='stage\".\"funds_requested_history',
    bases=[FundsRequestedMixin, models.Model],
)


class Committee(models.Model):
    # person = models.CharField(primary_key=True, max_length=8)
    person = models.ForeignKey(Person, on_delete=models.CASCADE)
    role = models.CharField(
        max_length=20, blank=True, null=True, choices=Choices("Chair", "Deputy Chair", "Member")
    )
    elected_on = models.DateField()
    expires_on = models.DateField(blank=True, null=True)
    active = models.BooleanField()
    # fund = models.CharField(max_length=2, blank=True, null=True)
    fund = models.ForeignKey(Fund, on_delete=models.CASCADE, blank=True, null=True)

    class Meta:
        db_table = 'stage\".\"committee'
        unique_together = (("person", "elected_on"),)


class ProposalPerson(models.Model):
    person_code = models.CharField(max_length=28, blank=True, null=True)
    person = models.ForeignKey(
        Person, on_delete=models.CASCADE, null=True, blank=True, related_name="+"
    )
    proposal_number = models.CharField(max_length=40, blank=True, null=True)
    proposal = models.ForeignKey(
        Proposal, on_delete=models.CASCADE, null=True, blank=True, related_name="+"
    )
    portal_app_id = models.CharField(max_length=40, blank=True, null=True)
    role_code = models.IntegerField(blank=True, null=True)
    person_title = models.CharField(max_length=140, blank=True, null=True)
    first_name = models.CharField(max_length=80, blank=True, null=True)
    initials = models.CharField(max_length=20, blank=True, null=True)
    other_names = models.CharField(max_length=200, blank=True, null=True)
    family_name = models.CharField(max_length=200, blank=True, null=True)
    label_name = models.CharField(max_length=200, blank=True, null=True)
    job_title = models.CharField(max_length=200, blank=True, null=True)
    department = models.TextField(blank=True, null=True)
    institution = models.TextField(blank=True, null=True)
    source = models.ForeignKey(
        Source, on_delete=models.CASCADE, null=True, blank=True, related_name="+"
    )

    postal_address = models.TextField(blank=True, null=True, editable=False)
    home_address = models.TextField(blank=True, null=True, editable=False)
    city = models.CharField(max_length=100, blank=True, null=True, editable=False)
    postcode = models.CharField(max_length=40, blank=True, null=True, editable=False)
    country = models.CharField(max_length=200, blank=True, null=True, editable=False)

    work_phone = models.CharField(max_length=120, blank=True, null=True)
    home_phone = models.CharField(max_length=80, blank=True, null=True)
    mobile_phone = models.CharField(max_length=80, blank=True, null=True)
    email_address = models.CharField(max_length=240, blank=True, null=True)
    phd_date = models.DateField(blank=True, null=True)
    phd_years_since = models.IntegerField(blank=True, null=True)
    phd_exemption_requested = models.BooleanField(blank=True, null=True)
    phd_exemption_granted = models.BooleanField(blank=True, null=True)
    phd_exemption_reason = models.TextField(blank=True, null=True)
    proposed_institution = models.TextField(blank=True, null=True)
    proposed_department = models.TextField(blank=True, null=True)
    proposed_college = models.TextField(blank=True, null=True)
    proposed_supervisor = models.TextField(blank=True, null=True)
    proposed_supervisor_email = models.TextField(blank=True, null=True)
    postdoc_positions = models.IntegerField(blank=True, null=True)
    residency_status = models.CharField(max_length=32, blank=True, null=True)
    residency_years = models.IntegerField(blank=True, null=True)
    gender = FixedCharField(
        max_length=1,
        blank=True,
        null=True,
        choices=Choices(
            ("D", "D"),
            ("F", "F"),
            ("M", "M"),
            ("N", "N"),
            ("X", "X"),
            ("f", "f"),
        ),
    )
    dobirth = models.DateField(blank=True, null=True)
    degree_year = models.CharField(max_length=16, blank=True, null=True)
    maori = models.BooleanField(blank=True, null=True)
    ethnicity1 = models.IntegerField(blank=True, null=True)
    ethnicity2 = models.IntegerField(blank=True, null=True)
    ethnicity3 = models.IntegerField(blank=True, null=True)

    class Meta:
        db_table = 'stage\".\"proposal_person'
        unique_together = (("person", "proposal", "source", "first_name", "family_name"),)


# class ContractKeyword(models.Model):
#     contract = models.ForeignKey("Contract", on_delete=models.CASCADE)
#     keyword = models.ForeignKey(Keyword, on_delete=models.CASCADE)

#     class Meta:
#         db_table = 'stage\".\"conract_keyword'
#         unique_together = (("contract", "keyword"),)


class ContractMixin:
    STATUS = Choices(
        "new", "draft", "preliminary", "submitted", "accepted", "archived", "withdrawn"
    )


class Contract(ContractMixin, models.Model):
    # state = StatusField(null=True, blank=True, choices_name="STATUS")
    state = FSMKeyField(
        ContractStatus,
        null=True,
        blank=True,
        related_name="contracts",
        on_delete=models.PROTECT,
        db_column="status",
    )
    # status = models.ForeignKey(
    #     ContractStatus,
    #     on_delete=models.PROTECT,
    #     null=True,
    #     blank=True,
    #     related_name="contracts",
    #     db_column="status",
    # )
    number = models.CharField(unique=True, max_length=40)
    refcode = models.CharField(
        null=True, blank=True, max_length=40, help_text="IE-Contracts REFCODE"
    )
    year = models.CharField(max_length=4, blank=True, null=True)
    source_code = models.CharField(max_length=255, blank=True, null=True)
    source = models.ForeignKey(
        Source, on_delete=models.CASCADE, related_name="contracts", null=True, blank=True
    )
    proposal = models.ForeignKey(Proposal, on_delete=models.CASCADE, blank=True, null=True)
    proposal_number = models.CharField(max_length=40, blank=True, null=True)
    principal = models.ForeignKey(
        Person,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name="contract_principal_for",
    )
    principal_code = models.CharField(max_length=8, blank=True, null=True)
    coordinator = models.ForeignKey(
        Person,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name="contract_coordinator_for",
    )
    coordinator_code = models.CharField(max_length=8, blank=True, null=True)
    supervisor_code = models.CharField(max_length=255, blank=True, null=True)
    supervisor = models.ForeignKey(
        Person,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name="supervisors",
    )
    # project = models.TextField(blank=True, null=True)
    project_title = models.CharField(max_length=500, blank=True, null=True)
    mf_round_yr = models.CharField(
        max_length=4, blank=True, null=True, help_text="MF Funding Round Start"
    )
    start_date = models.DateField(blank=True, null=True)
    end_date = models.DateField(blank=True, null=True)

    duration = models.IntegerField(blank=True, null=True)
    notes = models.TextField(blank=True, null=True)
    completed_on = models.DateField(blank=True, null=True)
    rccs = models.ManyToManyField(
        Rcc, blank=True,
        through="ContractRcc",
        related_name="contracts"
    )
    fors = models.ManyToManyField(
        FieldOfResearch,
        blank=True,
        related_name="contracts",
        through="ContractFor",
    )
    seos = models.ManyToManyField(
        Seo,
        blank=True,
        through="ContractSeo",
        related_name="contracts",
        verbose_name="SEOs",
    )
    seo_list = models.CharField(max_length=255, blank=True, null=True)
    category = models.CharField(max_length=2, blank=True, null=True)
    # keywords = models.CharField(max_length=255, blank=True, null=True)
    keyword_list = models.CharField(max_length=255, blank=True, null=True)
    # keywords = TaggableManager(
    keywords = models.ManyToManyField(
        Keyword,
        db_table='stage\".\"contract_keyword',
        related_name="contracts",
    )
    # fund = models.CharField(max_length=4, blank=True, null=True)
    seo_keyword_list = models.CharField(max_length=800, blank=True, null=True)
    seo_keywords = models.ManyToManyField(
        Keyword,
        verbose_name="SEO Keywords",
        db_table='stage\".\"contract_seo_keyword',
        related_name="+",
    )
    fund = models.ForeignKey(Fund, on_delete=models.CASCADE, blank=True, null=True)
    fund_code = models.CharField(max_length=4, blank=True, null=True)
    abstract = models.TextField(blank=True, null=True)
    url = models.CharField(max_length=120, blank=True, null=True)
    fin_received = models.BooleanField(blank=True, null=True)
    fin_supp = models.BooleanField(blank=True, null=True)
    code = models.CharField(max_length=3, blank=True, null=True)
    panel_code = models.CharField(max_length=3, blank=True, null=True)
    panels = models.ManyToManyField(
        Panel, blank=True, db_table='stage\".\"panel_contract', related_name="contracts"
    )

    # "ie-contracts"
    total_amount = models.IntegerField(null=True, blank=True)
    actual_amount = models.IntegerField(null=True, blank=True)
    currency = models.IntegerField(null=True, blank=True)
    source_db = models.CharField(max_length=30, null=True, blank=True)

    def __str__(self):
        return f"{self.number}: {self.project_title}"

    class Meta:
        db_table = 'stage\".\"contract'


class ContractVisionMatauranga(models.Model):

    number = models.CharField("contract number", max_length=40, blank=True, null=True)
    contract = models.ForeignKey(Contract, on_delete=models.CASCADE)
    code = models.ForeignKey(
        VisionMatauranga, on_delete=models.CASCADE, db_column="code"
    )
    share = models.PositiveSmallIntegerField(null=True, blank=True)

    class Meta:
        # verbose_name = ""
        # verbose_name_plural = ""
        db_table = 'stage\".\"contract_vm'
        # auto_created = True
        unique_together = (("contract", "code"),)


class ContractVisionMataurangaNotes(models.Model):

    number = models.CharField("contract number", max_length=40, unique=True)
    contract = models.OneToOneField(Contract, on_delete=models.CASCADE, blank=True, null=True)
    not_applicable = models.BooleanField(default=False)
    notes = models.TextField(null=True, blank=True)

    class Meta:
        db_table = 'stage\".\"contract_vm_notes'


class ContractSeo(models.Model):
    contract = models.ForeignKey(Contract, on_delete=models.CASCADE)
    seo = models.ForeignKey(
        Seo, on_delete=models.CASCADE, verbose_name="SEO"
    )
    share = models.PositiveSmallIntegerField(null=True, blank=True)

    def __str__(self):
        return self.code_id

    class Meta:
        db_table = 'stage\".\"contract_seo'
        unique_together = (("contract", "seo"),)
        verbose_name = "contract SEO"
        verbose_name_plural = "contract SEOs"



class ContractRcc(models.Model):
    contract = models.ForeignKey(Contract, on_delete=models.CASCADE)
    rcc = models.ForeignKey(
        Rcc, on_delete=models.CASCADE, verbose_name="RCC"
    )
    share = models.PositiveSmallIntegerField(default=True, null=True, blank=True)

    def __str__(self):
        return f"{self.rcc}"

    class Meta:
        # auto_created = True
        db_table = 'stage\".\"contract_rcc'
        unique_together = (("contract", "rcc"),)
        verbose_name = "contract RCC"
        verbose_name_plural = "contract RCCs"


class ContractFor(models.Model):
    contract = models.ForeignKey(Contract, on_delete=models.CASCADE)
    code = models.ForeignKey(
        "FieldOfResearch", db_column="code", on_delete=models.CASCADE, verbose_name="FOR"
    )
    share = models.PositiveSmallIntegerField(null=True, blank=True)

    def __str__(self):
        return self.code_id

    class Meta:
        # auto_created = True
        db_table = 'stage\".\"contract_for'
        unique_together = (("contract", "code"),)
        verbose_name = "contract FOR"
        verbose_name_plural = "contract FORs"


simple_history.register(
    Contract,
    inherit=True,
    table_name='stage\".\"contract_history',
    history_change_reason_field=models.CharField(max_length=400, null=True),
    bases=[ContractMixin, models.Model],
)


class ContractAmount(models.Model):
    contract = models.ForeignKey(
        Contract, on_delete=models.CASCADE, blank=True, null=True, related_name="amounts"
    )
    year = models.PositiveSmallIntegerField()
    amount = models.DecimalField(max_digits=10, decimal_places=4)

    class Meta:
        db_table = 'stage\".\"contract_amount'
        unique_together = (("contract", "year"),)


class ContractAllocation(models.Model):
    # contract = models.CharField(max_length=14, blank=True, null=True)
    contract = models.ForeignKey(Contract, on_delete=models.CASCADE, blank=True, null=True)
    contract_number = models.CharField(max_length=14, blank=True, null=True)
    period = models.IntegerField(blank=True, null=True)
    # rep_type = models.CharField(
    #     max_length=1,
    #     blank=True,
    #     null=True,
    #     help_text="Report Type (AFS)",
    #     choices=Choices(
    #         ("A", "Annual"),
    #         ("E", "Exchange"),
    #         ("F", "Final"),
    #         ("I", "Interim"),
    #         ("L", "Follow up"),
    #     ),
    # )
    allocation = models.DecimalField(max_digits=15, decimal_places=2, blank=True, null=True)
    contract_yr = models.DateField(blank=True, null=True)
    financial_yr = models.DateField(blank=True, null=True)
    # report_due = models.DateField(blank=True, null=True)
    # reported = models.BooleanField()
    # reported_date = models.DateField(blank=True, null=True)
    # assessed = models.BooleanField()
    # assessed_date = models.DateField(blank=True, null=True)
    # exported = models.BooleanField()
    # exported_date = models.DateField(blank=True, null=True)
    duration = models.IntegerField(blank=True, null=True)

    class Meta:
        db_table = 'stage\".\"contract_allocation'
        unique_together = (("contract", "contract_number", "period"),)


class ContractPanelAllocation(models.Model):
    contract = models.ForeignKey(Contract, on_delete=models.CASCADE, blank=True, null=True)
    contract_number = models.CharField(max_length=40, blank=True, null=True)
    period = models.IntegerField(blank=True, null=True)
    allocation = models.IntegerField(blank=True, null=True)
    panel = models.ForeignKey(Panel, on_delete=models.CASCADE, blank=True, null=True)
    panel_code = models.CharField(max_length=3, blank=True, null=True)

    class Meta:
        db_table = 'stage\".\"contract_panel_allocation'


class ContractTeam(models.Model):
    contract = models.ForeignKey(Contract, on_delete=models.CASCADE, blank=True, null=True)
    contract_number = models.CharField(max_length=40, blank=True, null=True)
    period = models.IntegerField(blank=True, null=True)
    contract_date = models.DateField(blank=True, null=True)
    code = models.IntegerField(blank=True, null=True)
    # person_code = models.CharField(max_length=8, blank=True, null=True, editable=False)
    person_name = models.CharField(max_length=255, blank=True, null=True)
    # person_code = models.CharField(max_length=8, blank=True, null=True)
    person_code = models.CharField(max_length=100, blank=True, null=True)
    person = models.ForeignKey(
        Person,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name="contract_teams",
    )
    role = models.ForeignKey(
        RoleType,
        on_delete=models.CASCADE,
        related_name="contract_teams",
        null=True,
        blank=True,
        db_column="role",
    )
    institution = models.CharField(max_length=255, blank=True, null=True)
    is_postdoc = models.BooleanField(blank=True, null=True)
    fte = models.FloatField(blank=True, null=True, help_text="Full Time Equivalent")
    country_name = models.CharField(max_length=200, blank=True, null=True)
    country = models.ForeignKey(
        Country,
        db_column="country",
        on_delete=models.CASCADE,
        blank=True,
        null=True,
        related_name="contract_teams",
    )
    notes = models.TextField(null=True, blank=True)

    class Meta:
        db_table = 'stage\".\"contract_team'
        unique_together = (("contract", "contract_number", "person", "person_name"),)


class ContractHost(models.Model):
    source = models.ForeignKey(
        Source, on_delete=models.CASCADE, related_name="hosts", null=True, blank=True
    )
    source_code = models.CharField(max_length=3, blank=True, null=True)
    coordinator = models.ForeignKey(
        Person,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name="contract_hosts",
    )
    coordinator_code = models.CharField(max_length=255, blank=True, null=True)
    grant_type = models.CharField(
        max_length=2, blank=True, null=True, choices=Choices("FF", "PF", "DF", "IP")
    )

    class Meta:
        db_table = 'stage\".\"contract_host'
        unique_together = (("source", "source_code", "coordinator", "coordinator_code"),)


class ContractVisit(models.Model):
    contract = models.ForeignKey(Contract, on_delete=models.CASCADE, blank=True, null=True)
    contract_number = models.CharField(max_length=40, blank=True, null=True)
    proposed_on = models.DateField(blank=True, null=True)
    visited = models.BooleanField()
    visited_on = models.DateField(blank=True, null=True)
    visited_by = models.CharField(max_length=255, blank=True, null=True)
    visit_type = models.CharField(max_length=1, blank=True, null=True, choices=Choices("M", "F"))
    is_completed = models.BooleanField(blank=True, null=True)

    class Meta:
        db_table = 'stage\".\"contract_visit'


def default_user():
    if (
        (c := simple_history.models.HistoricalRecords.context)
        and (r := getattr(c, "request", None))
        and (u := r.user)
    ):
        return u


class ContractLog(models.Model):
    STATUS = Choices("new", "draft", "active", "archived", "resolved")
    contract = models.ForeignKey(Contract, on_delete=models.CASCADE, blank=True, null=True)
    contract_number = models.CharField(max_length=40, blank=True, null=True)
    logged_on = models.DateField(blank=True, null=True, auto_now_add=True)
    logged_by = models.ForeignKey(
        User,
        blank=True,
        null=True,
        related_name="+",
        on_delete=models.PROTECT,
        default=default_user,
    )
    note = models.TextField(max_length=250, blank=True, null=True)
    due_date = models.DateField(blank=True, null=True)
    state = StatusField(default="new")

    def save(self, *args, **kwargs):
        if not self.logged_by:
            self.logged_by = default_user
        return super().save(*args, **kwargs)

    class Meta:
        db_table = 'stage\".\"contract_log'


class PublicationType(models.Model):
    code = models.CharField(unique=True, max_length=2)
    description = models.CharField(max_length=100, blank=True, null=True)

    def natural_key(self):
        return (self.code,)

    def __str__(self):
        return f"{self.code}: {self.description}"

    class Meta:
        db_table = 'stage\".\"publication_type'


class PublicationStatus(models.Model):
    # type = models.CharField(max_length=2)
    type = models.ForeignKey(PublicationType, on_delete=models.DO_NOTHING)
    code = models.CharField(max_length=3, db_index=True)
    description = models.CharField(max_length=100, blank=True, null=True)

    def natural_key(self):
        return (self.type, self.code,)

    def __str__(self):
        return f"{self.type.code}/{self.code}: {self.description}"

    class Meta:
        verbose_name_plural = "publication statuses"
        db_table = 'stage\".\"publication_status'
        unique_together = (("type", "code"),)


class Publication(models.Model):
    # pid = models.IntegerField(primary_key=True)
    doi = models.CharField(
        max_length=400, blank=True, null=True, help_text="Digital Object Identifier (DOI)"
    )
    rsnz_ref = models.IntegerField(blank=True, null=True)
    contract = models.ForeignKey(Contract, on_delete=models.CASCADE, blank=True, null=True)
    contract_number = models.CharField(max_length=40, blank=True, null=True)
    # pstatus = models.CharField(max_length=3, blank=True, null=True)
    # ptype = models.CharField(max_length=2, blank=True, null=True)
    type = models.ForeignKey(PublicationType, on_delete=models.DO_NOTHING, blank=True, null=True)
    status = models.ForeignKey(
        PublicationStatus, on_delete=models.DO_NOTHING, blank=True, null=True
    )
    status_date = models.DateField(blank=True, null=True)
    title = models.CharField(max_length=255, blank=True, null=True)
    title2 = models.CharField(max_length=100, blank=True, null=True)
    host = models.CharField(max_length=100, blank=True, null=True)
    journal = models.CharField(max_length=100, blank=True, null=True)
    publisher = models.CharField(max_length=100, blank=True, null=True)
    editor = models.CharField(max_length=100, blank=True, null=True)
    location = models.CharField(max_length=60, blank=True, null=True)
    url = models.CharField(max_length=150, blank=True, null=True)
    volume = models.CharField(max_length=10, blank=True, null=True)
    year_ref = models.IntegerField(blank=True, null=True)
    page_ref = models.CharField(max_length=14, blank=True, null=True)
    host_ref = models.CharField(max_length=10, blank=True, null=True)
    citations = models.IntegerField(blank=True, null=True)
    citations_date = models.DateField(blank=True, null=True)
    abstract = models.TextField(blank=True, null=True)
    uid = models.CharField(max_length=9, blank=True, null=True)
    updated_at = models.DateTimeField(blank=True, null=True)
    impact_factor = models.IntegerField(blank=True, null=True)
    impact_year = models.IntegerField(blank=True, null=True)
    xcr = models.FloatField(blank=True, null=True)
    isi_loc = models.CharField(max_length=50, blank=True, null=True)

    def __str__(self):
        return f"{self.contract_number}: {self.title}"

    class Meta:
        db_table = 'stage\".\"publication'


class CoordinatorRole(models.Model):
    code = FixedCharField(max_length=3, primary_key=True)
    description = models.CharField(max_length=255, blank=True, null=True)
    funds = models.ManyToManyField(
        Fund,
        blank=True,
        related_name="coordinator_roles",
        through="CoordinatorRoleFund",
    )

    def __str__(self):
        return f"{self.code}: {self.description}"

    class Meta:
        db_table = 'stage\".\"coordinator_role'


class CoordinatorRoleFund(models.Model):
    coordinator_role = models.ForeignKey(
        CoordinatorRole, db_column="coordinator_role", on_delete=models.CASCADE
    )
    fund = models.ForeignKey(Fund, on_delete=models.CASCADE)

    class Meta:
        # auto_created = True
        db_table = 'stage\".\"coordinator_role_fund'
        unique_together = (("coordinator_role", "fund"),)


class Coordinator(models.Model):
    source_code = models.CharField(max_length=255, blank=True, null=True)
    source = models.ForeignKey(
        Source, on_delete=models.SET_NULL, blank=True, null=True, related_name="coordinators"
    )
    person_code = models.CharField(max_length=255, blank=True, null=True)
    person = models.ForeignKey(
        Person,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name="coordinators",
    )
    # role = models.CharField(max_length=255, blank=True, null=True)
    role = models.ForeignKey(
        CoordinatorRole,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name="coordinators",
        db_column="role",
    )
    is_active = models.BooleanField(blank=True, null=True)
    comments = models.CharField(max_length=255, blank=True, null=True)

    def __str__(self):
        return f"{self.source.code}/{self.role}: {self.person}"

    class Meta:
        db_table = 'stage\".\"coordinator'
        unique_together = (("role", "person", "source"),)


# class SourceType(models.Model):
#     source = models.CharField(max_length=3, blank=True, null=True)
#     institution = models.CharField(max_length=60, blank=True, null=True)
#     sector = models.CharField(max_length=50, blank=True, null=True)
#     provider_type = models.CharField(max_length=50, blank=True, null=True)

#     class Meta:
#         managed = False
#         db_table = "stage\".\"source_type"


class Referee(models.Model):
    proposal_number = models.CharField(max_length=40, blank=True, null=True)
    proposal = models.ForeignKey(Proposal, on_delete=models.CASCADE, blank=True, null=True)
    person_code = models.CharField(max_length=8, blank=True, null=True)
    person = models.ForeignKey(
        Person, on_delete=models.CASCADE, null=True, blank=True, related_name="referees"
    )
    document_date = models.DateField(blank=True, null=True)
    code = models.IntegerField(blank=True, null=True)
    response = models.CharField(max_length=12, blank=True, null=True)
    ic = models.BooleanField(blank=True, null=True)
    email = models.BooleanField(blank=True, null=True)
    due_date = models.DateField(blank=True, null=True)
    grade_a = models.DecimalField(max_digits=2, decimal_places=1, blank=True, null=True)
    grade_b = models.DecimalField(max_digits=2, decimal_places=1, blank=True, null=True)
    was_email_sent = models.BooleanField(blank=True, null=True)
    post = models.BooleanField(blank=True, null=True)
    app_response = models.CharField(max_length=1, blank=True, null=True)
    is_acknowledged = models.CharField(max_length=1, blank=True, null=True)
    url = models.CharField(max_length=100, blank=True, null=True)

    class Meta:
        db_table = 'stage\".\"referee'
        unique_together = (("proposal", "person"),)


# class ContractReporting(models.Model):
#     contract_number = models.CharField(max_length=14, blank=True, null=True)
#     contract = models.ForeignKey(
#         Contract, on_delete=models.CASCADE, blank=True, null=True, related_name="reportings"
#     )
#     period = models.IntegerField(blank=True, null=True)
#     rep_type = FixedCharField(
#         max_length=1,
#         blank=True,
#         null=True,
#         choices=Choices(
#             ("A", "Annual"),
#             ("E", "Exchange"),
#             ("F", "Final"),
#             ("I", "Interim"),
#             ("L", "Follow up"),
#         ),
#     )
#     report_due = models.DateField(blank=True, null=True)
#     reported = models.BooleanField()
#     reported_date = models.DateField(blank=True, null=True)
#     assessed = models.BooleanField()
#     assessed_date = models.DateField(blank=True, null=True)
#     exported = models.BooleanField()
#     exported_date = models.DateField(blank=True, null=True)
#     duration = models.IntegerField(blank=True, null=True)


#     reportid = models.CharField(unique=True, max_length=255, blank=True, null=True)

#     date_first_remind = models.DateField(blank=True, null=True)
#     assessor = models.CharField(max_length=255, blank=True, null=True)

#     email_acknowledgement = models.CharField(max_length=255, blank=True, null=True)
#     notes = models.CharField(max_length=255, blank=True, null=True)

#     class Meta:
#         db_table = "stage\".\"contract_reporting"


class ContractReporting(models.Model):
    # recno = models.AutoField(primary_key=True)
    contract_number = models.CharField(max_length=40, blank=True, null=True)
    contract = models.ForeignKey(Contract, on_delete=models.CASCADE, blank=True, null=True)
    report_id = models.CharField(unique=True, max_length=255, blank=True, null=True)
    period = models.IntegerField(blank=True, null=True)
    type = models.CharField(
        max_length=1,
        blank=True,
        null=True,
        choices=Choices(
            ("A", "Annual"),
            ("E", "Exchange"),
            ("F", "Final"),
            ("I", "Interim"),
            ("L", "Follow up"),
        ),
        help_text="Reporting Type",
    )
    due_date = models.DateField(blank=True, null=True)
    # request_info_date = models.DateField(blank=True, null=True, help_text="Date that RO/applicants is first emailed for more information")
    reported = models.BooleanField(blank=True, null=True)
    reported_date = models.DateField(blank=True, null=True)
    assessed = models.BooleanField(blank=True, null=True)
    assessed_date = models.DateField(blank=True, null=True)
    exported = models.BooleanField(blank=True, null=True)
    exported_date = models.DateField(blank=True, null=True)
    date_first_remind = models.DateField(blank=True, null=True)
    assessor = models.CharField(max_length=255, blank=True, null=True)
    email_acknowledgement = models.CharField(max_length=255, blank=True, null=True)
    is_confidential = models.BooleanField(default=False, blank=True, null=True)
    is_highlighted = models.BooleanField(default=False, blank=True, null=True)
    notes = models.TextField(blank=True, null=True)
    notes2 = models.TextField(blank=True, null=True)
    duration = models.IntegerField(blank=True, null=True)

    class Meta:
        db_table = 'stage\".\"contract_reporting'
        unique_together = (("contract", "contract_number", "period", "type", "due_date"),)


class ReportContent(models.Model):
    report_id = models.CharField(unique=True, max_length=255, blank=True, null=True)
    ja = models.IntegerField(blank=True, null=True)
    cp = models.IntegerField(blank=True, null=True)
    bk = models.IntegerField(blank=True, null=True)
    bc = models.IntegerField(blank=True, null=True)
    international_collaborations = models.IntegerField(blank=True, null=True)
    awards = models.IntegerField("Awards/Grants", blank=True, null=True)
    awards_national = models.SmallIntegerField(blank=True, null=True)
    awards_international = models.SmallIntegerField(blank=True, null=True)
    award_notes = models.TextField(help_text="Notes on Awards/Grants", blank=True, null=True)
    impact = models.TextField(blank=True, null=True)
    international_exchanges = models.IntegerField(blank=True, null=True)
    natinal_conference_presenations = models.IntegerField(blank=True, null=True)
    international_conference_presentations = models.IntegerField(blank=True, null=True)
    other = models.CharField(max_length=255, blank=True, null=True)
    outreach = models.IntegerField(blank=True, null=True)
    media_work = models.IntegerField(blank=True, null=True)
    employment_post_award = models.CharField(max_length=255, blank=True, null=True)
    achievement_enabled_by_fellowship = models.TextField(blank=True, null=True)
    progress_comment = models.TextField(blank=True, null=True)
    principal = models.CharField(max_length=255, blank=True, null=True)
    vm = models.TextField(blank=True, null=True)
    data_repositories = models.TextField(db_column='data_repositories', blank=True, null=True)
    national_conference_presentations = models.SmallIntegerField(blank=True, null=True)

    def __str__(self):
        return self.report_id or f"ID: {self.pk}"

    class Meta:
        db_table = 'stage\".\"report_content'


class RftContrib(models.Model):
    category = models.CharField(max_length=255, blank=True, null=True, unique=True)
    duration = models.IntegerField(blank=True, null=True)
    rft_contribution = models.FloatField(blank=True, null=True)
    fund_activity = models.CharField(max_length=255, blank=True, null=True)

    class Meta:
        db_table = 'stage\".\"rft_contrib'


class CollaboratorCountry(models.Model):
    proposal_number = models.CharField(max_length=40, blank=True, null=True)
    proposal = models.ForeignKey(
        Proposal, on_delete=models.CASCADE, blank=True, null=True, related_name="+"
    )
    country_name = models.CharField(max_length=50, blank=True, null=True)
    country = models.ForeignKey(
        Country,
        db_column="country",
        on_delete=models.CASCADE,
        blank=True,
        null=True,
        related_name="+",
    )
    role_code = models.IntegerField(blank=True, null=True)
    app_status = models.CharField(max_length=20, blank=True, null=True)
    source_code = models.CharField(max_length=3, blank=True, null=True)
    source = models.ForeignKey(
        Source, on_delete=models.SET_NULL, blank=True, null=True, related_name="+"
    )

    class Meta:
        db_table = 'stage\".\"collaborator_country'
        unique_together = (("proposal", "country", "source"),)


class ContractEvent(models.Model):
    contract = models.ForeignKey(Contract, on_delete=models.CASCADE, blank=True, null=True)
    contract_number = models.CharField(max_length=20, blank=True, null=True)
    event_no = models.IntegerField(blank=True, null=True)
    event_name = models.CharField(max_length=255, blank=True, null=True)
    event_type = models.ForeignKey(
        EventType,
        db_column="event_type",
        on_delete=models.CASCADE,
        blank=True,
        null=True,
        related_name="contract_events",
    )
    city = models.CharField(max_length=255, blank=True, null=True)
    from_country_code3 = models.CharField(max_length=255, blank=True, null=True)
    from_country = models.ForeignKey(
        Country,
        db_column="from_country",
        on_delete=models.CASCADE,
        blank=True,
        null=True,
        related_name="+",
    )
    to_country_code3 = models.CharField(max_length=255, blank=True, null=True)
    to_country = models.ForeignKey(
        Country,
        db_column="to_country",
        on_delete=models.CASCADE,
        blank=True,
        null=True,
        related_name="+",
    )
    start_date = models.DateField(blank=True, null=True)
    end_date = models.DateField(blank=True, null=True)
    predicted_amount = models.DecimalField(max_digits=10, decimal_places=4, blank=True, null=True)
    currency = models.CharField(max_length=255, blank=True, null=True)
    note = models.CharField(max_length=255, blank=True, null=True)

    class Meta:
        db_table = 'stage\".\"contract_event'


class ProposalExchange(models.Model):
    proposal_number = models.CharField(max_length=40, blank=True, null=True)
    proposal = models.ForeignKey(
        Proposal, on_delete=models.CASCADE, blank=True, null=True, related_name="exchanges"
    )
    traveller = models.CharField(max_length=255, blank=True, null=True)
    country_name = models.CharField(max_length=255, blank=True, null=True)
    country = models.ForeignKey(
        Country,
        db_column="country",
        on_delete=models.SET_NULL,
        blank=True,
        null=True,
        related_name="proposal_exchanges",
    )
    start_date = models.DateField(blank=True, null=True)
    duration_days = models.PositiveSmallIntegerField(blank=True, null=True)

    class Meta:
        db_table = 'stage\".\"proposal_exchange'
        # unique_together = (("proposal", "country", "traveller", "country_name", "start_date"),)


class ContractExchange(models.Model):
    contract = models.ForeignKey(
        Contract, on_delete=models.CASCADE, blank=True, null=True, related_name="exchanges"
    )
    contract_number = models.CharField(max_length=20, blank=True, null=True)
    duration_days = models.CharField(max_length=255, blank=True, null=True)
    start_date_value = models.CharField(max_length=255, blank=True, null=True)
    start_date = models.DateField(blank=True, null=True)
    country_name = models.CharField(max_length=255, blank=True, null=True)
    country = models.ForeignKey(
        Country,
        db_column="country",
        on_delete=models.SET_NULL,
        blank=True,
        null=True,
        related_name="contract_exchanges",
    )
    traveller = models.CharField(max_length=255, blank=True, null=True)
    is_reported = models.BooleanField()
    notes = models.CharField(max_length=255, blank=True, null=True, help_text="Reported notes")

    class Meta:
        db_table = 'stage\".\"contract_exchange'
        # unique_together = (("contract", "country", "traveller", "country_name", "start_date"),)


class CollaborationPartner(models.Model):
    person = models.ForeignKey(
        Person,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name="collaboration_partners",
    )
    role_code = models.IntegerField(blank=True, null=True)
    app_status = models.CharField(
        max_length=20, blank=True, null=True, choices=Choices("Archived", "Released")
    )
    proposal = models.ForeignKey(
        Proposal,
        on_delete=models.CASCADE,
        blank=True,
        null=True,
        related_name="collaboration_partners",
    )

    class Meta:
        db_table = 'stage\".\"collaboration_partner'
        unique_together = (("person", "proposal"),)



class VariationLookup(models.Model):
    level = models.IntegerField(blank=True, null=True)
    description = models.TextField(blank=True, null=True)

    def __str__(self):
        return f"{self.level}: {self.description}"

    class Meta:
        db_table = 'stage\".\"variation_lookup'

