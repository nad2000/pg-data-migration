from django.contrib import admin
from simple_history.admin import SimpleHistoryAdmin
from . import models


class CommitteeInline(admin.StackedInline):
    extra = 0
    model = models.Committee
    view_on_site = False
    autocomplete_fields = ["person"]


@admin.register(models.Source)
class SourceAdmin(admin.ModelAdmin):
    list_display = (
        "code",
        "legal_name",
        "is_active",
    )
    search_fields = ["code", "legal_name"]


@admin.register(models.Person)
class PersonAdmin(admin.ModelAdmin):
    list_display = (
        "code",
        "orcid",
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
    search_fields = [
        "person",
        "title",
        "firstname",
        "lastname",
        "salutation",
        "friendly_name",
        "label_name",
    ]
    autocomplete_fields = ["source"]
    exclude = ["email"]

    class PersonEmailAddressInline(admin.StackedInline):
        model = models.PersonEmailAddress
        extra = 0
        view_on_site = False

    inlines = [PersonEmailAddressInline, CommitteeInline]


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
    search_fields = [
        "code",
        "code3",
        "description",
    ]

    inlines = [PanelInline, CommitteeInline]


@admin.register(models.Panel)
class PanelAdmin(admin.ModelAdmin):
    list_display = ("code", "state", "description", "active", "fund")
    list_filter = ("active",)
    search_fields = ["code", "description"]

    class PanellistInline(admin.StackedInline):
        extra = 0
        model = models.Panellist
        view_on_site = False
        autocomplete_fields = ["person"]

    # class FundInline(admin.StackedInline):
    #     extra = 0
    #     model = models.Fund
    #     view_on_site = False

    inlines = [PanellistInline]


@admin.register(models.Proposal)
class ProposalAdmin(SimpleHistoryAdmin):
    list_display = (
        "number",
        "state",
        "active",
        # "principal",
        "category",
        "fund",
        "quartile",
    )
    list_filter = ("active", "fund", "state")
    # raw_id_fields = ("panels", "keywords")
    autocomplete_fields = [
        "principal",
        "coordinator",
        "fund",
    ]
    search_fields = ["number", "project"]

    class TeamInline(admin.StackedInline):
        model = models.ProposalTeam
        extra = 0
        view_on_site = False
        autocomplete_fields = ["person"]

    class FundsRequestedInline(admin.StackedInline):
        model = models.FundsRequested
        extra = 0
        view_on_site = False
        exclude = ["state"]

    inlines = [TeamInline, FundsRequestedInline]


@admin.register(models.Keyword)
class KeywordedItemAdmin(admin.ModelAdmin):
    class KeywordedItemInline(admin.StackedInline):
        model = models.KeywordedItem

    inlines = [KeywordedItemInline]
    list_display = ["name", "slug"]
    ordering = ["name", "slug"]
    search_fields = ["name"]
    prepopulated_fields = {"slug": ["name"]}


@admin.register(models.Contract)
class ContractAdmin(SimpleHistoryAdmin):
    list_display = (
        "number",
        "category",
        "fund",
        "state",
    )
    list_filter = ("fund", "state")
    # raw_id_fields = ("panels", "keywords")
    autocomplete_fields = [
        "principal",
        "coordinator",
        "fund",
        "proposal",
    ]

    class TeamInline(admin.StackedInline):
        model = models.ContractTeam
        extra = 0
        view_on_site = False
        autocomplete_fields = ["person"]

    class AllocationInline(admin.StackedInline):
        model = models.ContractAllocation
        extra = 0
        view_on_site = False

    class PanelAllocationInline(admin.StackedInline):
        model = models.ContractPanelAllocation
        extra = 0
        view_on_site = False
        autocomplete_fields = ["panel"]

    class VisitInline(admin.StackedInline):
        model = models.ContractVisit
        extra = 0
        view_on_site = False
        autocomplete_fields = ["panel"]

    inlines = [TeamInline, AllocationInline, PanelAllocationInline]


@admin.register(models.CoordinatorRole)
class CoordinatorRoleAdmin(admin.ModelAdmin):
    list_display = (
        "code",
        "description",
    )
    search_fields = ["code", "description"]
    # raw_id_fields = ("panels", "keywords")
