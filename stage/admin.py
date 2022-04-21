from django.contrib import admin
from . import models


@admin.register(models.Person)
class PersonAdmin(admin.ModelAdmin):
    list_display = (
        "id",
        "person",
        "orc_id",
        "activity",
        "title",
        "initials",
        "firstname",
        "lastname",
        "salutation",
        "friendly_name",
        "label_name",
        "source",
        "position",
        "department",
        "active",
    )
    list_filter = (
        "active",
        "publish",
        "maori_descent",
        "date_added",
        "date_changed",
        "ref_update_request",
        "date_update_request",
    )


@admin.register(models.Rcc)
class RccAdmin(admin.ModelAdmin):
    list_display = ("rcc", "description", "source", "code")


@admin.register(models.Ethnicity)
class EthnicityAdmin(admin.ModelAdmin):
    list_display = ("code", "group")


@admin.register(models.Fund)
class FundAdmin(admin.ModelAdmin):
    class PanelInline(admin.StackedInline):
        extra = 0
        model = models.Panel
        view_on_site = False

    list_display = (
        "code",
        "code3",
        "description",
        "cost_centre",
        "catalyst_cost_centre",
    )

    inlines = [
        PanelInline,
    ]


@admin.register(models.Panel)
class PanelAdmin(admin.ModelAdmin):
    list_display = ("code", "state", "description", "active", "fund")
    list_filter = ("active",)


@admin.register(models.Proposal)
class ProposalAdmin(admin.ModelAdmin):
    list_display = (
        "state",
        "number",
        "principal",
        "coordinator",
        "project",
        "decision",
        "active",
        "funds_requested",
        "notation",
        "rcc",
        "category",
        "fund",
        "summary",
        "abstract",
        "quartile",
    )
    list_filter = ("principal", "coordinator", "active", "fund")
    raw_id_fields = ("panels", "keywords")
