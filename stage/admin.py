from django.contrib import admin
from simple_history.admin import SimpleHistoryAdmin

from . import models


class CommitteeInline(admin.StackedInline):
    extra = 0
    model = models.Committee
    view_on_site = False
    autocomplete_fields = ["person", "fund"]
    classes = ["collapse"]


@admin.register(models.Source)
class SourceAdmin(admin.ModelAdmin):
    list_display = (
        "code",
        "institution",
        "is_active",
    )
    autocomplete_fields = ["coordinator"]
    search_fields = ["code", "institution", "legal_name"]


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
        "code",
        "title",
        "firstname",
        "lastname",
        "salutation",
        "friendly_name",
        "label_name",
    ]
    autocomplete_fields = ["country", "source", "rccs"]
    exclude = ["email"]
    readonly_fields = ["country_name"]

    class PersonEmailAddressInline(admin.TabularInline):
        model = models.PersonEmailAddress
        extra = 0
        view_on_site = False

    class EthnicityInline(admin.TabularInline):
        # def __init__(self, *args, **kwargs):
        #     super().__init__(*args, **kwargs)

        model = models.PersonEthnicity
        fields = ["ethnicity", "rank", "who"]
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class RccInline(admin.TabularInline):
        model = models.PersonRcc
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    inlines = [PersonEmailAddressInline, RccInline, EthnicityInline, CommitteeInline]


@admin.register(models.Rcc)
class RccAdmin(admin.ModelAdmin):
    list_display = ("rcc", "description", "source", "code")
    search_fields = ["code", "description", "rcc"]


@admin.register(models.Seo)
class SeoAdmin(admin.ModelAdmin):
    list_display = ("code", "description", "source")
    search_fields = ["code", "description"]


@admin.register(models.Ethnicity)
class EthnicityAdmin(admin.ModelAdmin):
    list_display = ("code", "group")


@admin.register(models.Fund)
class FundAdmin(admin.ModelAdmin):
    class PanelInline(admin.StackedInline):
        extra = 0
        model = models.Panel
        view_on_site = False
        classes = ["collapse"]

    class CoordinatorRolesInline(admin.TabularInline):
        extra = 0
        model = models.CoordinatorRole.funds.through
        # view_on_site = False
        verbose_name = "Coordinator Role"
        verbose_name_plural = "Coordinator Roles"
        # show_change_link = False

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
    filter_horizontal = ("coordinator_roles",)

    inlines = [PanelInline, CommitteeInline, CoordinatorRolesInline]


@admin.register(models.Panel)
class PanelAdmin(admin.ModelAdmin):
    list_display = ("code", "state", "description", "active", "fund")
    list_filter = ("active",)
    search_fields = ["code", "description"]

    class PanellistInline(admin.StackedInline):
        extra = 0
        model = models.Panellist
        view_on_site = False
        autocomplete_fields = ["person", "fund"]

        # def get_queryset(self, *args, **kwargs):
        #     return super().get_queryset(*args, **kwargs).prefetch_related("person").prefetch_related("fund")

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
    filter_horizontal = ["panels", "rccs"]
    autocomplete_fields = [
        "principal",
        "coordinator",
        "fund",
        "source",
        "panels",
        "rccs",
        "seos",
        "keywords",
        "seo_keywords",
    ]
    search_fields = ["number", "project"]
    readonly_fields = [
        "portal_number",
        "source_code",
        "principal_code",
        "coordinator_code",
        "panel_list",
        "keyword_list",
        "seo_keyword_list",
    ]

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
    search_fields = ["number"]
    autocomplete_fields = [
        "principal",
        "coordinator",
        "fund",
        "panels",
        "proposal",
        "source",
        "supervisor",
        "rccs",
        "seos",
        "seo_keywords",
    ]

    class TeamInline(admin.StackedInline):
        model = models.ContractTeam
        extra = 0
        view_on_site = False
        autocomplete_fields = ["person", "country"]
        classes = ["collapse"]

    class AllocationInline(admin.StackedInline):
        model = models.ContractAllocation
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class PanelAllocationInline(admin.StackedInline):
        model = models.ContractPanelAllocation
        extra = 0
        view_on_site = False
        autocomplete_fields = ["panel"]
        classes = ["collapse"]

    class VisitInline(admin.StackedInline):
        model = models.ContractVisit
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class ExchangeInline(admin.StackedInline):
        model = models.ContractExchange
        extra = 0
        view_on_site = False
        autocomplete_fields = ["country"]
        exclude = ["contract_number"]
        classes = ["collapse"]

    class EventInline(admin.StackedInline):
        model = models.ContractEvent
        extra = 0
        view_on_site = False
        autocomplete_fields = ["from_country", "to_country"]
        exclude = ["contract_number"]
        classes = ["collapse"]

    inlines = [TeamInline, AllocationInline, PanelAllocationInline, VisitInline, ExchangeInline]


@admin.register(models.CoordinatorRole)
class CoordinatorRoleAdmin(admin.ModelAdmin):
    list_display = (
        "code",
        "description",
    )
    filter_horizontal = ("funds",)
    search_fields = ["code", "description"]


@admin.register(models.Coordinator)
class CoordinatorAdmin(admin.ModelAdmin):
    list_display = (
        "person",
        "role",
    )
    list_filter = ("role",)
    search_fields = ["soure__institution", "person__code", "person__firstname", "person__lastname"]
    autocomplete_fields = ["source", "person"]


@admin.register(models.PublicationType)
class PublicationTypeAdmin(admin.ModelAdmin):
    list_display = ("code", "description")
    search_fields = ("code", "description")


@admin.register(models.PublicationStatus)
class PublicationStatusAdmin(admin.ModelAdmin):
    list_display = ("code", "description")
    list_filter = ("type",)
    autocomplete_fields = ["type"]
    search_fields = ["code", "description"]


@admin.register(models.Publication)
class PublicationAdmin(admin.ModelAdmin):
    list_display = (
        "contract_number",
        "status_date",
    )
    list_filter = ("status__code", "status_date")
    autocomplete_fields = [
        "contract",
        "status",
    ]
    search_fields = ["contract_number"]


@admin.register(models.Category)
class CategoryAdmin(admin.ModelAdmin):
    list_display = (
        "code",
        "description",
    )
    search_fields = (
        "code",
        "description",
    )


@admin.register(models.Country)
class CountryAdmin(admin.ModelAdmin):
    list_display = ["code", "code3", "name"]
    search_fields = ["name", "code", "code3"]
