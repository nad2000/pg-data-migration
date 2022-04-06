# -*- coding: utf-8 -*-
from django.contrib import admin

from .models import *


@admin.register(ArFundsRequested)
class ArFundsRequestedAdmin(admin.ModelAdmin):
    list_display = ("id", "proposal", "period", "year", "requested")


@admin.register(ArPanelFull)
class ArPanelFullAdmin(admin.ModelAdmin):
    list_display = ("id", "proposal", "panel")


@admin.register(ArPanelPreliminary)
class ArPanelPreliminaryAdmin(admin.ModelAdmin):
    list_display = ("id", "proposal", "panel")


@admin.register(ArProposalFull)
class ArProposalFullAdmin(admin.ModelAdmin):
    list_display = (
        "id",
        "proposal",
        "principal",
        "coordinator",
        "project",
        "decision",
        "active",
        "panels",
        "fundsrequested",
        "notation",
        "rcc",
        "category",
        "keywords",
        "fund",
        "abstract",
    )
    list_filter = ("active",)


@admin.register(ArProposalFullTeam)
class ArProposalFullTeamAdmin(admin.ModelAdmin):
    list_display = (
        "id",
        "proposal",
        "period",
        "code",
        "person",
        "role",
        "postdoc",
        "fte",
    )
    list_filter = ("postdoc",)


@admin.register(ArProposalPrelimTeam)
class ArProposalPrelimTeamAdmin(admin.ModelAdmin):
    list_display = (
        "id",
        "proposal",
        "code",
        "person",
        "role",
        "postdoc",
        "fte",
    )
    list_filter = ("postdoc",)


@admin.register(ArProposalPreliminary)
class ArProposalPreliminaryAdmin(admin.ModelAdmin):
    list_display = (
        "proposal",
        "principal",
        "coordinator",
        "project",
        "decision",
        "active",
        "panels",
        "rcc",
        "category",
        "keywords",
        "summary",
    )
    list_filter = ("active",)


@admin.register(ArRccFull)
class ArRccFullAdmin(admin.ModelAdmin):
    list_display = ("id", "proposal", "rcc")


@admin.register(ArRccPreliminary)
class ArRccPreliminaryAdmin(admin.ModelAdmin):
    list_display = ("id", "proposal", "rcc")


@admin.register(Committee)
class CommitteeAdmin(admin.ModelAdmin):
    list_display = ("person", "role", "elected", "expires", "active", "fund")
    list_filter = ("elected", "expires", "active")


@admin.register(Contract)
class ContractAdmin(admin.ModelAdmin):
    list_display = (
        "contract",
        "proposal",
        "principal",
        "coordinator",
        "project",
        "mfroundyr",
        "duration",
        "notation",
        "year",
        "completed",
        "rcc",
        "category",
        "keywords",
        "fund",
        "abstract",
        "url",
        "finreceived",
        "finsupp",
    )
    list_filter = ("mfroundyr", "completed", "finreceived", "finsupp")


@admin.register(ContractAllocations)
class ContractAllocationsAdmin(admin.ModelAdmin):
    list_display = (
        "recno",
        "contract",
        "period",
        "reptype",
        "allocation",
        "contractyr",
        "financialyr",
        "reportdue",
        "reported",
        "reporteddate",
        "assessed",
        "assesseddate",
        "exported",
        "exporteddate",
        "duration",
    )
    list_filter = (
        "contractyr",
        "financialyr",
        "reportdue",
        "reported",
        "reporteddate",
        "assessed",
        "assesseddate",
        "exported",
        "exporteddate",
    )


@admin.register(ContractLogs)
class ContractLogsAdmin(admin.ModelAdmin):
    list_display = ("id", "contract", "logdate", "lognote")
    list_filter = ("logdate",)


@admin.register(ContractPartner)
class ContractPartnerAdmin(admin.ModelAdmin):
    list_display = ("contract", "partner", "role", "comment")


@admin.register(ContractTeam)
class ContractTeamAdmin(admin.ModelAdmin):
    list_display = (
        "recno",
        "contract",
        "period",
        "contractyr",
        "code",
        "person",
        "role",
        "postdoc",
        "fte",
    )
    list_filter = ("contractyr", "postdoc")


@admin.register(ContractVisits)
class ContractVisitsAdmin(admin.ModelAdmin):
    list_display = (
        "id",
        "contract",
        "dateproposed",
        "visited",
        "datevisited",
        "visittype",
        "completed",
    )
    list_filter = ("dateproposed", "visited", "datevisited", "completed")


@admin.register(ContractsWithdrawn)
class ContractsWithdrawnAdmin(admin.ModelAdmin):
    list_display = (
        "contract",
        "proposal",
        "principal",
        "coordinator",
        "project",
        "mfroundyr",
        "duration",
        "notation",
        "year",
        "completed",
        "rcc",
        "category",
        "keywords",
        "fund",
        "abstract",
        "url",
        "finreceived",
        "finsupp",
    )
    list_filter = ("mfroundyr", "completed", "finreceived", "finsupp")


@admin.register(CoorRoles)
class CoorRolesAdmin(admin.ModelAdmin):
    list_display = ("id", "role", "description")


@admin.register(EthnicityMaster)
class EthnicityMasterAdmin(admin.ModelAdmin):
    list_display = ("ethniccode", "ethnicgroup")


@admin.register(FundActivity)
class FundActivityAdmin(admin.ModelAdmin):
    list_display = (
        "id",
        "fund",
        "fund_3code",
        "funddescription",
        "costcentre",
        "catalyst_costcentre",
    )


@admin.register(FundType)
class FundTypeAdmin(admin.ModelAdmin):
    list_display = ("id", "category", "grant")


@admin.register(FundsRequested)
class FundsRequestedAdmin(admin.ModelAdmin):
    list_display = ("id", "proposal", "period", "year", "requested")


@admin.register(IwiMaster)
class IwiMasterAdmin(admin.ModelAdmin):
    list_display = ("iwi", "iwi_desc")


@admin.register(PanelContract)
class PanelContractAdmin(admin.ModelAdmin):
    list_display = ("id", "proposal", "panel")


@admin.register(PanelFull)
class PanelFullAdmin(admin.ModelAdmin):
    list_display = ("id", "proposal", "panel")


@admin.register(PanelMaster)
class PanelMasterAdmin(admin.ModelAdmin):
    list_display = ("id", "panel", "description", "active", "fund")
    list_filter = ("active",)


@admin.register(PanelPreliminary)
class PanelPreliminaryAdmin(admin.ModelAdmin):
    list_display = ("id", "proposal", "panel")


@admin.register(Panellist)
class PanellistAdmin(admin.ModelAdmin):
    list_display = (
        "id",
        "panel",
        "person",
        "role",
        "elected",
        "expires",
        "active",
        "fund",
        "fundtype",
    )
    list_filter = ("elected", "expires", "active")


@admin.register(People)
class PeopleAdmin(admin.ModelAdmin):
    list_display = (
        "person",
        "orc_id",
        "activity",
        "title",
        "initials",
        "firstname",
        "surname",
        "salutation",
        "friendlyname",
        "labelname",
        "source",
        "position",
        "address",
        "delivery",
        "pocode",
        "city",
        "country",
        "phone",
        "extension",
        "fax",
        "phonepvt",
        "email",
        "institution",
        "department",
        "active",
        "notation",
        "publish",
        "rcccomment",
        "gender",
        "maoridescent",
        "yearhipd",
        "yearhipdsince",
        "marsdennewsletter",
        "yearadded",
        "usewhen",
        "url",
        "date_added",
        "date_changed",
        "ref_update_request",
        "date_update_request",
    )
    list_filter = (
        "active",
        "publish",
        "maoridescent",
        "marsdennewsletter",
        "date_added",
        "date_changed",
        "ref_update_request",
        "date_update_request",
    )


@admin.register(PeopleEthnicity)
class PeopleEthnicityAdmin(admin.ModelAdmin):
    list_display = ("person", "rank", "ethnicity", "date_lastchange", "who")
    list_filter = ("date_lastchange",)


@admin.register(PeopleIwi)
class PeopleIwiAdmin(admin.ModelAdmin):
    list_display = ("person", "rank", "iwi", "date_lastchange", "who")
    list_filter = ("date_lastchange",)


@admin.register(ProposalFull)
class ProposalFullAdmin(admin.ModelAdmin):
    list_display = (
        "proposal",
        "principal",
        "coordinator",
        "project",
        "decision",
        "active",
        "panels",
        "fundsrequested",
        "notation",
        "rcc",
        "category",
        "keywords",
        "fund",
        "abstract",
    )
    list_filter = ("active",)


@admin.register(ProposalFullTeam)
class ProposalFullTeamAdmin(admin.ModelAdmin):
    list_display = (
        "proposal",
        "period",
        "code",
        "person",
        "role",
        "postdoc",
        "fte",
        "recno",
    )
    list_filter = ("postdoc",)


@admin.register(ProposalMaster)
class ProposalMasterAdmin(admin.ModelAdmin):
    list_display = ("proposal", "year", "source", "number", "coordinator")


@admin.register(ProposalPrelimTeam)
class ProposalPrelimTeamAdmin(admin.ModelAdmin):
    list_display = (
        "id",
        "proposal",
        "code",
        "person",
        "role",
        "postdoc",
        "fte",
    )
    list_filter = ("postdoc",)


@admin.register(ProposalPreliminary)
class ProposalPreliminaryAdmin(admin.ModelAdmin):
    list_display = (
        "proposal",
        "principal",
        "coordinator",
        "project",
        "decision",
        "active",
        "panels",
        "rcc",
        "category",
        "keywords",
        "quartile",
        "summary",
    )
    list_filter = ("active",)


@admin.register(Publication)
class PublicationAdmin(admin.ModelAdmin):
    list_display = (
        "pid",
        "rsnzref",
        "contract",
        "pstatus",
        "pstatus_date",
        "ptype",
        "title",
        "title2",
        "host",
        "journal",
        "publisher",
        "editor",
        "location",
        "url",
        "volume",
        "yearref",
        "pageref",
        "hostref",
        "citations",
        "citationsdate",
        "abstract",
        "uid",
        "lastupdate",
        "impactfactor",
        "impactyear",
        "xcr",
        "isi_loc",
    )
    list_filter = ("pstatus_date", "citationsdate", "lastupdate")


@admin.register(PublicationStatus)
class PublicationStatusAdmin(admin.ModelAdmin):
    list_display = ("ptype", "pstatus", "description")


@admin.register(PublicationType)
class PublicationTypeAdmin(admin.ModelAdmin):
    list_display = ("ptype", "description")


@admin.register(RccContract)
class RccContractAdmin(admin.ModelAdmin):
    list_display = ("id", "contract", "rcc")


@admin.register(RccFull)
class RccFullAdmin(admin.ModelAdmin):
    list_display = ("proposal", "rcc", "recno")


@admin.register(RccMaster)
class RccMasterAdmin(admin.ModelAdmin):
    list_display = ("rcc", "description", "source", "code")


@admin.register(RccPeople)
class RccPeopleAdmin(admin.ModelAdmin):
    list_display = ("id", "person", "rcc")


@admin.register(RccPreliminary)
class RccPreliminaryAdmin(admin.ModelAdmin):
    list_display = ("id", "proposal", "rcc")


@admin.register(Referees)
class RefereesAdmin(admin.ModelAdmin):
    list_display = (
        "id",
        "proposal",
        "referee",
        "documents",
        "code",
        "response",
        "ic",
        "email",
        "duedate",
        "gradea",
        "gradeb",
        "emailsent",
        "post",
        "appresponse",
        "acknowledged",
        "url",
    )
    list_filter = (
        "documents",
        "ic",
        "email",
        "duedate",
        "emailsent",
        "post",
    )


@admin.register(SeoMaster)
class SeoMasterAdmin(admin.ModelAdmin):
    list_display = ("seo", "description", "source")


@admin.register(Source)
class SourceAdmin(admin.ModelAdmin):
    list_display = (
        "source",
        "isactive",
        "institution",
        "legalname",
        "altname",
        "grid",
        "coordinator",
        "address",
        "notes",
        "lastregistration",
        "generatefrom",
        "generateto",
        "contractno",
        "cyear",
    )
    list_filter = ("isactive",)


@admin.register(System)
class SystemAdmin(admin.ModelAdmin):
    list_display = ("id", "fldid", "fldtype", "fldvalue")


@admin.register(ToaMaster)
class ToaMasterAdmin(admin.ModelAdmin):
    list_display = ("id", "toa", "description", "source")


@admin.register(Visionmatauranga)
class VisionmataurangaAdmin(admin.ModelAdmin):
    list_display = ("id", "innovation", "taiao", "hauora", "matauranga")
    list_filter = ("innovation", "taiao", "hauora", "matauranga")


@admin.register(Author)
class AuthorAdmin(admin.ModelAdmin):
    list_display = (
        "pid",
        "person",
        "seq",
        "name",
        "surname",
        "firstname",
        "initials",
        "isi_loc",
    )
    search_fields = (
        "name",
        "surname",
        "firstname",
    )
