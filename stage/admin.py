from django.contrib import admin
from simple_history.admin import SimpleHistoryAdmin
from django import forms

from . import models

admin.site.site_url = "/start"
admin.site.site_header = "Research Funding Data Administration"
admin.site.site_title = "RFDA - Research Funding Data Administration"
admin.site.index_title = "Research Funding Data Administration"


class RFDAModelAdminMixin:
    def get_form(self, request, obj=None, change=False, **kwargs):
        form = super().get_form(request, obj=obj, change=change, **kwargs)
        for f in form.base_fields.values():
            if f.help_text:
                f.widget.attrs.update({"placeholder": f.help_text, "title": f.help_text})
        return form

    @property
    def media(self):
        return super().media + forms.Media(
            css={"screen": ["//code.jquery.com/ui/1.13.2/themes/base/jquery-ui.css"]},
            js=["https://code.jquery.com/ui/1.13.2/jquery-ui.js"],
        )


class ModelAdmin(RFDAModelAdminMixin, admin.ModelAdmin):
    pass


@admin.register(models.Iwi)
class IwiAdmin(ModelAdmin):
    show_close_button = True
    search_fields = ("code", "description")
    list_display = ("code", "description")


class CommitteeInline(admin.StackedInline):
    extra = 0
    model = models.Committee
    view_on_site = False
    autocomplete_fields = ["person", "fund"]
    classes = ["collapse"]


@admin.register(models.Source)
class SourceAdmin(ModelAdmin):
    show_close_button = True
    list_display = (
        "code",
        "institution",
        "is_active",
        "ror"
    )
    autocomplete_fields = ["coordinator"]
    search_fields = ["code", "institution", "legal_name"]


@admin.register(models.Person)
class PersonAdmin(ModelAdmin):
    show_close_button = True
    fieldsets = (
        (
            None,
            {
                "fields": (
                    (
                        "code",
                        "orcid",
                        "activity",
                    ),
                    ("title", "firstname", "lastname", "initials"),
                    "gender",
                )
            },
        ),
        (
            "Other names",
            {
                "classes": ("collapse",),
                "fields": (
                    "salutation",
                    (
                        "friendly_name",
                        "label_name",
                        "other_names",
                    ),
                ),
            },
        ),
        (
            None,
            {
                "fields": (
                    ("source", "source_code"),
                    "department",
                    "position",
                )
            },
        ),
        # (
        #     "Addresses",
        #     {
        #         "fields": (
        #             "address",
        #             "delivery",
        #             "home_address",
        #             "postal_address",
        #             ("city", "postcode"),
        #             ("country_name", "country"),
        #         )
        #     },
        # ),
        (
            "Addition information",
            {
                "classes": ("collapse",),
                "fields": (
                    # "email",
                    "institution",
                    "notes",
                    "publish",
                    "rcc_comment",
                    "date_of_birth",
                    "maori_descent",
                    "year_hipd",
                    "year_hipd_since",
                    "marsden_newsletter",
                    "year_added",
                    "use_when",
                    "url",
                    ("date_added", "date_changed"),
                    "ref_update_request",
                    "date_update_request",
                    "degree_year",
                    "phd_date",
                    "phd_years_since",
                    "phd_exemption_requested",
                    "phd_exemption_granted",
                    "phd_exemption_reason",
                    "residency_status",
                    "residency_years",
                ),
            },
        ),
    )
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
        "institution",
        "date_added",
        "date_changed",
    ]
    autocomplete_fields = ["country", "source", "rccs", "iwies", "ethnicities"]
    exclude = ["email"]
    readonly_fields = ["country_name", "source_code"]

    def get_queryset(self, request):
        qs = super().get_queryset(request)
        return qs.select_related("source")

    class PersonIdentifierInline(admin.TabularInline):
        model = models.PersonIdentifier
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class PersonCareerStageInline(admin.TabularInline):
        model = models.PersonCareerStage
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class AffiliationInline(admin.TabularInline):
        model = models.Affiliation
        extra = 0
        view_on_site = False
        classes = ["collapse"]
        exclude = ["person_code"]
        readonly_fields = ["institution"]

    class PersonAddressInline(admin.StackedInline):
        model = models.PersonAddress
        extra = 0
        view_on_site = False
        classes = ["collapse"]
        readonly_fields = ["country_name"]
        autocomplete_fields = ["country", "source"]

    class PersonContactNumberInline(admin.TabularInline):
        model = models.PersonContactNumber
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class PersonEmailAddressInline(admin.TabularInline):
        model = models.PersonEmailAddress
        extra = 0
        view_on_site = False
        autocomplete_fields = ["source"]

    class EthnicityInline(admin.TabularInline):
        # def __init__(self, *args, **kwargs):
        #     super().__init__(*args, **kwargs)

        model = models.PersonEthnicity
        fields = ["ethnicity", "rank", "who"]
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    # class RccInline(admin.TabularInline):
    #     model = models.PersonRcc
    #     extra = 0
    #     view_on_site = False
    #     classes = ["collapse"]

    class ForInline(admin.TabularInline):
        model = models.PersonFor
        autocomplete_fields = ["code"]
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    inlines = [
        PersonAddressInline,
        PersonContactNumberInline,
        PersonEmailAddressInline,
        ForInline,
        EthnicityInline,
        CommitteeInline,
        PersonIdentifierInline,
        PersonCareerStageInline,
        AffiliationInline,
    ]


@admin.register(models.Rcc)
class RccAdmin(ModelAdmin):
    show_close_button = True
    list_display = ("code", "description", "source", "code")
    search_fields = ["code", "description", "rcc"]

    def has_module_permission(self, request):
        return False


@admin.register(models.FieldOfResearch)
class FieldOfResearchAdmin(ModelAdmin):
    show_close_button = True
    list_display = ("code", "definition", "rcc", "is_active")
    search_fields = ["code", "description", "rcc"]
    autocomplete_fields = ["rcc"]

    def get_queryset(self, request):
        qs = super().get_queryset(request)
        return qs.select_related("rcc")


@admin.register(models.Seo)
class SeoAdmin(ModelAdmin):
    show_close_button = True
    list_display = ("code", "description", "source")
    search_fields = ["code", "description"]


@admin.register(models.Ethnicity)
class EthnicityAdmin(ModelAdmin):
    show_close_button = True
    list_display = ("code", "group")
    search_fields = ("code", "group")


@admin.register(models.Fund)
class FundAdmin(ModelAdmin):
    show_close_button = True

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
        "is_active",
    )
    search_fields = [
        "code",
        "code3",
        "description",
    ]
    # filter_horizontal = ("coordinator_roles",)

    inlines = [PanelInline, CommitteeInline, CoordinatorRolesInline]


@admin.register(models.Panel)
class PanelAdmin(ModelAdmin):
    show_close_button = True
    list_display = ("code", "state", "description", "is_active", "fund")
    list_filter = (("fund", admin.RelatedOnlyFieldListFilter), "state",)
    search_fields = ["code", "description"]
    fields = (("state", "is_active"), "code", "description", "fund")
    readonly_fields = ("is_active",)

    def is_active(self, obj):
        return obj.is_active

    is_active.boolean = True
    is_active.short_description = "Is active?"

    def get_queryset(self, request):
        qs = super().get_queryset(request)
        return qs.select_related("fund")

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


@admin.register(models.ContractStatus)
class ContractStatusAdmin(admin.ModelAdmin):
    list_display = ("code", "description")


@admin.register(models.Proposal)
class ProposalAdmin(RFDAModelAdminMixin, SimpleHistoryAdmin):
    show_close_button = True
    date_hierarchy = "start_date"
    list_display = (
        "number",
        "state",
        "active",
        "is_preliminary",
        # "principal",
        "category",
        "fund",
        # "quartile",
        "start_date",
    )
    list_filter = ("active", "year", "source_db", ("fund", admin.RelatedOnlyFieldListFilter), "state", "is_preliminary")
    # filter_horizontal = ["panels", "rccs"]
    filter_horizontal = ["panels"]
    autocomplete_fields = [
        "principal",
        "coordinator",
        "fund",
        "source",
        "panels",
        # "rccs",
        "seos",
        "keywords",
        "seo_keywords",
    ]
    search_fields = ["number", "project_title"]
    readonly_fields = [
        "portal_number",
        "source_code",
        "principal_code",
        "coordinator_code",
        "panel_list",
        "keyword_list",
        "seo_keyword_list",
    ]
    fieldsets = (
        (
            None,
            {
                "fields": (
                    (
                        "number",
                        "state",
                        "portal_number",
                    ),
                    "year",
                    "start_date",
                    "active",
                    "project_title",
                    "decision",
                    ("source", "source_code"),
                    ("principal", "principal_code"),
                    ("coordinator", "coordinator_code"),
                    ("panels", "panel_list"),
                    "category",
                    ("fund_type", "fund"),
                    "abstract",
                    "summary",
                    # "quartile",
                    "part_time",
                    "return_to_nz",
                    "is_employed",
                    "long_list",
                    "is_phd_exempt",
                    "duration",
                )
            },
        ),
        (
            "Additional Information",
            {
                "classes": ("collapse",),
                "fields": (
                    "fund_period",
                    "funds_requested",
                    "catalyst_stream",
                    "notes",
                    "interview_list",
                    "fellows_list",
                    "pi_title",
                    "keyword_list",
                    "seo_keyword_list",
                ),
            },
        ),
    )

    class TeamInline(admin.StackedInline):
        model = models.ProposalTeam
        extra = 0
        view_on_site = False
        autocomplete_fields = ["person"]

    class FundsRequestedInline(admin.TabularInline):
        model = models.FundsRequested
        extra = 0
        view_on_site = False
        exclude = ["state"]

    class ForInline(admin.TabularInline):
        model = models.ProposalFor
        autocomplete_fields = ["code"]
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class ToaInline(admin.TabularInline):
        model = models.ProposalToa
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class SeoInline(admin.TabularInline):
        model = models.ProposalSeo
        autocomplete_fields = ["seo"]
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class VisionMataurangaInline(admin.TabularInline):
        model = models.ProposalVisionMatauranga
        autocomplete_fields = ["code"]
        exclude = ["number"]
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class VisionMataurangaNotesInline(admin.StackedInline):
        model = models.ProposalVisionMataurangaNotes
        exclude = ["number"]
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class RccInline(admin.TabularInline):
        model = models.ProposalRcc
        autocomplete_fields = ["rcc"]
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    inlines = [
        TeamInline, 
        FundsRequestedInline, 
        ToaInline, 
        SeoInline, 
        ForInline, 
        RccInline, 
        VisionMataurangaInline,
        VisionMataurangaNotesInline,
    ]

    def get_queryset(self, request):
        qs = super().get_queryset(request)
        return qs.select_related("fund")


@admin.register(models.Keyword)
class KeywordedItemAdmin(ModelAdmin):
    show_close_button = True

    class KeywordedItemInline(admin.StackedInline):
        model = models.KeywordedItem

    inlines = [KeywordedItemInline]
    list_display = ["name", "slug"]
    ordering = ["name", "slug"]
    search_fields = ["name"]
    prepopulated_fields = {"slug": ["name"]}


@admin.register(models.Contract)
class ContractAdmin(RFDAModelAdminMixin, SimpleHistoryAdmin):
    show_close_button = True
    date_hierarchy = "start_date"
    list_display = (
        "number",
        "category",
        "fund",
        "state",
        "start_date",
        "end_date",
    )
    list_filter = ("year", "source_db", ("fund", admin.RelatedOnlyFieldListFilter), "state")
    search_fields = ["number", "project_title"]
    autocomplete_fields = [
        "principal",
        # "coordinator",
        "fund",
        "panels",
        "proposal",
        "source",
        "supervisor",
        "rccs",
        "seos",
        "seo_keywords",
    ]
    fieldsets = [
        (
            None,
            {
                "fields": [
                    (
                        "state",
                        # "status",
                        "completed_on",
                    ),
                    ("number", "refcode", "year"),
                    "project_title",
                    ("source", "source_code"),
                    ("proposal", "proposal_number"),
                    ("principal", "principal_code"),
                    # ("coordinator", "coordinator_code"),
                    # ("supervisor", "supervisor_code"),
                    ("start_date", "end_date", "duration"),
                    "category",
                    ("fund", "fund_code"),
                    ("fin_received", "fin_supp"),
                    "code",
                ],
            },
        ),
        (
            "Additional Information",
            {
                "classes": ("collapse",),
                "fields": [
                    "panel_code",
                    ("total_amount", "actual_amount", "currency"),
                    "url",
                    "abstract",
                    "notes",
                    "mf_round_yr",
                    "seo_list",
                    "keyword_list",
                    "seo_keyword_list",
                ],
            },
        ),
    ]
    readonly_fields = [
        "source_code",
        "proposal_number",
        "principal_code",
        # "coordinator_code",
        # "supervisor_code",
        "seo_list",
        "keyword_list",
        "seo_keyword_list",
        "fund_code",
        "panel_code",
    ]

    def get_queryset(self, request):
        qs = super().get_queryset(request)
        return qs.select_related("fund")

    class TeamInline(admin.StackedInline):
        model = models.ContractTeam
        extra = 0
        view_on_site = False
        autocomplete_fields = ["person", "country"]
        exclude = ["contract_number"]
        classes = ["collapse"]

    class ReportingInline(admin.StackedInline):
        model = models.ContractReporting
        exclude = ["contract_number"]
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class AllocationInline(admin.TabularInline):
        model = models.ContractAllocation
        exclude = ["contract_number"]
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

    class LogInline(admin.TabularInline):
        model = models.ContractLog
        extra = 0
        view_on_site = False
        # autocomplete_fields = ["from_country", "to_country"]
        readonly_fields = ["contract_number", "logged_by", "logged_on"]
        exclude = ["contract_number"]
        classes = ["collapse"]

    class ForInline(admin.TabularInline):
        model = models.ContractFor
        extra = 0
        view_on_site = False
        autocomplete_fields = ["code"]
        classes = ["collapse"]

    class VisionMataurangaInline(admin.TabularInline):
        model = models.ContractVisionMatauranga
        autocomplete_fields = ["code"]
        exclude = ["number"]
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class VisionMataurangaNotesInline(admin.StackedInline):
        model = models.ContractVisionMataurangaNotes
        exclude = ["number"]
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class SeoInline(admin.TabularInline):
        model = models.ContractSeo
        autocomplete_fields = ["seo"]
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    class RccInline(admin.TabularInline):
        model = models.ContractRcc
        autocomplete_fields = ["rcc"]
        extra = 0
        view_on_site = False
        classes = ["collapse"]

    inlines = [
        ForInline,
        RccInline, 
        SeoInline, 
        VisionMataurangaInline,
        VisionMataurangaNotesInline,
        TeamInline,
        AllocationInline,
        PanelAllocationInline,
        ReportingInline,
        VisitInline,
        ExchangeInline,
        EventInline,
        LogInline,
    ]


@admin.register(models.CoordinatorRole)
class CoordinatorRoleAdmin(ModelAdmin):
    show_close_button = True
    list_display = (
        "code",
        "description",
    )
    # filter_horizontal = ("funds",)
    search_fields = ["code", "description"]


@admin.register(models.Coordinator)
class CoordinatorAdmin(ModelAdmin):
    show_close_button = True
    list_display = (
        "person",
        "role",
    )
    list_filter = ("role",)
    search_fields = ["soure__institution", "person__code", "person__firstname", "person__lastname"]
    autocomplete_fields = ["source", "person"]

    def get_queryset(self, request):
        qs = super().get_queryset(request)
        return qs.select_related("person", "source", "role")


@admin.register(models.PublicationType)
class PublicationTypeAdmin(ModelAdmin):
    show_close_button = True
    list_display = ("code", "description")
    search_fields = ("code", "description")


@admin.register(models.PublicationStatus)
class PublicationStatusAdmin(ModelAdmin):
    def get_queryset(self, request):
        qs = super().get_queryset(request)
        return qs.select_related("type")

    show_close_button = True
    list_display = ("code", "type", "description")
    list_filter = ("type",)
    autocomplete_fields = ["type"]
    search_fields = ["code", "description"]


@admin.register(models.Publication)
class PublicationAdmin(ModelAdmin):
    @admin.display(description="Contract proposal")
    def proposal_number(self, obj):
        return obj.contract and obj.contract.proposal and obj.contract.proposal.number

    def get_queryset(self, request):
        qs = super().get_queryset(request)
        return qs.select_related("contract", "contract__proposal")

    show_close_button = True
    list_display = (
        "contract_number",
        "title",
        "proposal_number",
        "status_date",
    )
    list_filter = ("status__code", "status_date")
    autocomplete_fields = [
        "contract",
        "status",
    ]
    search_fields = ["contract_number", "title", "contract__proposal__number"]
    fieldsets = (
        (
            None,
            {
                "fields": (
                    "doi",
                    "rsnz_ref",
                    ("contract", "contract_number"),
                    "type",
                    ("status", "status_date"),
                    ("title", "title2"),
                    "host",
                    "journal",
                    "publisher",
                    "editor",
                    "location",
                    "url",
                    "volume",
                    "year_ref",
                    "page_ref",
                    "host_ref",
                    "citations",
                    "citations_date",
                    "abstract",
                    "uid",
                    "updated_at",
                    "impact_factor",
                    "impact_year",
                    "xcr",
                    "isi_loc",
                )
            },
        ),
    )
    readonly_fields = ("contract_number", "updated_at", "contract")


@admin.register(models.Category)
class CategoryAdmin(ModelAdmin):
    show_close_button = True
    list_display = (
        "code",
        "description",
    )
    search_fields = (
        "code",
        "description",
    )


@admin.register(models.Country)
class CountryAdmin(ModelAdmin):
    show_close_button = True
    list_display = ["code", "code3", "name"]
    search_fields = ["name", "code", "code3"]


@admin.register(models.VisionMatauranga)
class VisionMataurangaAdmin(ModelAdmin):
    list_display = ("code", "framework", "description")
    search_fields = ["code", "description"]


@admin.register(models.TypeOfActivity)
class TypeOfActivityAdmin(ModelAdmin):
    list_display = ("code", "description", "source")


@admin.register(models.FundType)
class FundTypeAdmin(ModelAdmin):
    ##Activitylist_display = ("code", "description", "source")
    pass


@admin.register(models.VariationLookup)
class VariationLookupAdmin(ModelAdmin):
    ##Activitylist_display = ("code", "description", "source")
    pass


@admin.register(models.ReportContent)
class ReportContentAdmin(ModelAdmin):
    ##Activitylist_display = ("code", "description", "source")
    pass
