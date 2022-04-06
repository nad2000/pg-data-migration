from django.db import models

# This is an auto-generated Django model module.
# You'll have to do the following manually to clean this up:
#   * Rearrange models' order
#   * Make sure each model has one field with primary_key=True
#   * Make sure each ForeignKey and OneToOneField has `on_delete` set to the desired behavior
#   * Remove `managed = False` lines if you wish to allow Django to create, modify, and delete the table
# Feel free to rename the models, but don't rename db_table values or field names.


class ArFundsRequested(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    period = models.IntegerField(blank=True, null=True)
    year = models.CharField(max_length=4, blank=True, null=True)
    requested = models.DecimalField(max_digits=15, decimal_places=2, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "Ar_Funds_Requested"


class ArPanelFull(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    panel = models.CharField(max_length=3, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "Ar_Panel_Full"


class ArPanelPreliminary(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    panel = models.CharField(max_length=3, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "Ar_Panel_Preliminary"


class ArProposalFull(models.Model):
    proposal = models.CharField(unique=True, max_length=10, blank=True, null=True)
    principal = models.CharField(max_length=7, blank=True, null=True)
    coordinator = models.CharField(max_length=7, blank=True, null=True)
    project = models.TextField(blank=True, null=True)
    decision = models.CharField(max_length=3, blank=True, null=True)
    active = models.BooleanField()
    panels = models.CharField(max_length=30, blank=True, null=True)
    fundsrequested = models.DecimalField(max_digits=15, decimal_places=2, blank=True, null=True)
    notation = models.TextField(blank=True, null=True)
    rcc = models.FloatField(blank=True, null=True)
    category = models.CharField(max_length=2, blank=True, null=True)
    keywords = models.CharField(max_length=255, blank=True, null=True)
    fund = models.CharField(max_length=4, blank=True, null=True)
    abstract = models.TextField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = "Ar_Proposal_Full"


class ArProposalFullTeam(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    period = models.IntegerField(blank=True, null=True)
    code = models.IntegerField(blank=True, null=True)
    person = models.CharField(max_length=7, blank=True, null=True)
    role = models.CharField(max_length=2, blank=True, null=True)
    postdoc = models.BooleanField()
    fte = models.FloatField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = "Ar_Proposal_Full_Team"


class ArProposalPrelimTeam(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    code = models.IntegerField(blank=True, null=True)
    person = models.CharField(max_length=7, blank=True, null=True)
    role = models.CharField(max_length=2, blank=True, null=True)
    postdoc = models.BooleanField()
    fte = models.FloatField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = "Ar_Proposal_Prelim_Team"
        unique_together = (("proposal", "code"),)


class ArProposalPreliminary(models.Model):
    proposal = models.CharField(primary_key=True, max_length=10)
    principal = models.CharField(max_length=7, blank=True, null=True)
    coordinator = models.CharField(max_length=7, blank=True, null=True)
    project = models.TextField(blank=True, null=True)
    decision = models.CharField(max_length=3, blank=True, null=True)
    active = models.BooleanField()
    panels = models.CharField(max_length=30, blank=True, null=True)
    rcc = models.IntegerField(blank=True, null=True)
    category = models.CharField(max_length=2, blank=True, null=True)
    keywords = models.CharField(max_length=255, blank=True, null=True)
    summary = models.TextField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = '"Ar_Proposal_Preliminary"'


class ArRccFull(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    rcc = models.CharField(max_length=6, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "Ar_Rcc_Full"


class ArRccPreliminary(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    rcc = models.CharField(max_length=6, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "Ar_Rcc_Preliminary"


class Committee(models.Model):
    person = models.CharField(primary_key=True, max_length=7)
    role = models.CharField(max_length=20, blank=True, null=True)
    elected = models.DateTimeField()
    expires = models.DateTimeField(blank=True, null=True)
    active = models.BooleanField()
    fund = models.CharField(max_length=2, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "Committee"
        unique_together = (("person", "elected"),)


class Contract(models.Model):
    contract = models.CharField(primary_key=True, max_length=14)
    proposal = models.CharField(max_length=15, blank=True, null=True)
    principal = models.CharField(max_length=7, blank=True, null=True)
    coordinator = models.CharField(max_length=7, blank=True, null=True)
    project = models.TextField(blank=True, null=True)
    mfroundyr = models.DateTimeField(blank=True, null=True)
    duration = models.IntegerField(blank=True, null=True)
    notation = models.TextField(blank=True, null=True)
    year = models.CharField(max_length=4, blank=True, null=True)
    completed = models.DateTimeField(blank=True, null=True)
    rcc = models.CharField(max_length=6, blank=True, null=True)
    category = models.CharField(max_length=2, blank=True, null=True)
    keywords = models.CharField(max_length=255, blank=True, null=True)
    fund = models.CharField(max_length=4, blank=True, null=True)
    abstract = models.TextField(blank=True, null=True)
    url = models.CharField(max_length=120, blank=True, null=True)
    finreceived = models.BooleanField()
    finsupp = models.BooleanField()

    class Meta:
        managed = False
        db_table = "Contract"


class ContractAllocations(models.Model):
    recno = models.AutoField(primary_key=True)
    contract = models.CharField(max_length=14, blank=True, null=True)
    period = models.IntegerField(blank=True, null=True)
    reptype = models.CharField(max_length=1, blank=True, null=True)
    allocation = models.DecimalField(max_digits=15, decimal_places=2, blank=True, null=True)
    contractyr = models.DateTimeField(blank=True, null=True)
    financialyr = models.DateTimeField(blank=True, null=True)
    reportdue = models.DateTimeField(blank=True, null=True)
    reported = models.BooleanField()
    reporteddate = models.DateTimeField(blank=True, null=True)
    assessed = models.BooleanField()
    assesseddate = models.DateTimeField(blank=True, null=True)
    exported = models.BooleanField()
    exporteddate = models.DateTimeField(blank=True, null=True)
    duration = models.IntegerField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = "Contract_Allocations"


class ContractLogs(models.Model):
    contract = models.CharField(max_length=14, blank=True, null=True)
    logdate = models.DateTimeField(blank=True, null=True)
    lognote = models.CharField(max_length=250, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "Contract_Logs"


class ContractPartner(models.Model):
    contract = models.CharField(primary_key=True, max_length=14)
    partner = models.CharField(max_length=3)
    role = models.CharField(max_length=2, blank=True, null=True)
    comment = models.TextField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = "Contract_Partner"
        unique_together = (("contract", "partner"),)


class ContractTeam(models.Model):
    recno = models.AutoField(primary_key=True)
    contract = models.CharField(max_length=14, blank=True, null=True)
    period = models.IntegerField(blank=True, null=True)
    contractyr = models.DateTimeField(blank=True, null=True)
    code = models.IntegerField(blank=True, null=True)
    person = models.CharField(max_length=7, blank=True, null=True)
    role = models.CharField(max_length=2, blank=True, null=True)
    postdoc = models.BooleanField()
    fte = models.FloatField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = "Contract_Team"


class ContractVisits(models.Model):
    contract = models.CharField(max_length=14, blank=True, null=True)
    dateproposed = models.DateTimeField(blank=True, null=True)
    visited = models.BooleanField()
    datevisited = models.DateTimeField(blank=True, null=True)
    visittype = models.CharField(max_length=1, blank=True, null=True)
    completed = models.BooleanField()

    class Meta:
        managed = False
        db_table = "contract_visits"


class ContractsWithdrawn(models.Model):
    contract = models.CharField(primary_key=True, max_length=14)
    proposal = models.CharField(max_length=15, blank=True, null=True)
    principal = models.CharField(max_length=7, blank=True, null=True)
    coordinator = models.CharField(max_length=7, blank=True, null=True)
    project = models.TextField(blank=True, null=True)
    mfroundyr = models.DateTimeField(blank=True, null=True)
    duration = models.IntegerField(blank=True, null=True)
    notation = models.TextField(blank=True, null=True)
    year = models.CharField(max_length=4, blank=True, null=True)
    completed = models.DateTimeField(blank=True, null=True)
    rcc = models.CharField(max_length=6, blank=True, null=True)
    category = models.CharField(max_length=2, blank=True, null=True)
    keywords = models.CharField(max_length=255, blank=True, null=True)
    fund = models.CharField(max_length=4, blank=True, null=True)
    abstract = models.TextField(blank=True, null=True)
    url = models.CharField(max_length=120, blank=True, null=True)
    finreceived = models.BooleanField()
    finsupp = models.BooleanField()

    class Meta:
        managed = False
        db_table = "contracts_withdrawn"


class CoorRoles(models.Model):
    role = models.CharField(max_length=255, blank=True, null=True)
    description = models.CharField(max_length=255, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "coor_roles"


class EthnicityMaster(models.Model):
    ethniccode = models.CharField(primary_key=True, max_length=255)
    ethnicgroup = models.CharField(max_length=50, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "ethnicity_master"


class FundActivity(models.Model):
    fund = models.CharField(unique=True, max_length=2, blank=True, null=True)
    fund_3code = models.CharField(max_length=255, blank=True, null=True)
    funddescription = models.CharField(max_length=255, blank=True, null=True)
    costcentre = models.IntegerField(blank=True, null=True)
    catalyst_costcentre = models.IntegerField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = "fund_activity"


class FundType(models.Model):
    category = models.CharField(max_length=2, blank=True, null=True)
    grant = models.CharField(max_length=255, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "fund_type"


class FundsRequested(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    period = models.IntegerField(blank=True, null=True)
    year = models.CharField(max_length=4, blank=True, null=True)
    requested = models.DecimalField(max_digits=15, decimal_places=2, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "funds_requested"


class IwiMaster(models.Model):
    iwi = models.CharField(primary_key=True, max_length=255)
    iwi_desc = models.CharField(max_length=255, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "iwi_master"


class PanelContract(models.Model):
    proposal = models.CharField(max_length=15, blank=True, null=True)
    panel = models.CharField(max_length=3, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "panel_contract"


class PanelFull(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    panel = models.CharField(max_length=3, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "panel_full"


class PanelMaster(models.Model):
    panel = models.CharField(max_length=3, blank=True, null=True)
    description = models.CharField(max_length=255, blank=True, null=True)
    active = models.BooleanField()
    fund = models.CharField(max_length=2, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "panel_master"


class PanelPreliminary(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    panel = models.CharField(max_length=3, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "panel_preliminary"


class Panellist(models.Model):
    panel = models.CharField(max_length=3, blank=True, null=True)
    person = models.CharField(max_length=7, blank=True, null=True)
    role = models.CharField(max_length=20, blank=True, null=True)
    elected = models.DateTimeField(blank=True, null=True)
    expires = models.DateTimeField(blank=True, null=True)
    active = models.BooleanField()
    fund = models.CharField(max_length=2, blank=True, null=True)
    fundtype = models.CharField(max_length=255, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "panellist"


class People(models.Model):
    person = models.CharField(primary_key=True, max_length=7)
    orc_id = models.CharField(max_length=20, blank=True, null=True)
    activity = models.CharField(max_length=2, blank=True, null=True)
    title = models.CharField(max_length=35, blank=True, null=True)
    initials = models.CharField(max_length=5, blank=True, null=True)
    firstname = models.CharField(max_length=15, blank=True, null=True)
    surname = models.CharField(max_length=25, blank=True, null=True)
    salutation = models.CharField(max_length=50, blank=True, null=True)
    friendlyname = models.CharField(max_length=50, blank=True, null=True)
    labelname = models.CharField(max_length=50, blank=True, null=True)
    source = models.CharField(max_length=3, blank=True, null=True)
    position = models.CharField(max_length=60, blank=True, null=True)
    address = models.TextField(blank=True, null=True)
    delivery = models.TextField(blank=True, null=True)
    pocode = models.CharField(max_length=8, blank=True, null=True)
    city = models.CharField(max_length=25, blank=True, null=True)
    country = models.CharField(max_length=30, blank=True, null=True)
    phone = models.CharField(max_length=20, blank=True, null=True)
    extension = models.CharField(max_length=5, blank=True, null=True)
    fax = models.CharField(max_length=20, blank=True, null=True)
    phonepvt = models.CharField(max_length=20, blank=True, null=True)
    email = models.CharField(max_length=50, blank=True, null=True)
    institution = models.CharField(max_length=60, blank=True, null=True)
    department = models.CharField(max_length=60, blank=True, null=True)
    active = models.BooleanField()
    notation = models.TextField(blank=True, null=True)
    publish = models.BooleanField()
    rcccomment = models.TextField(blank=True, null=True)
    gender = models.CharField(max_length=1, blank=True, null=True)
    maoridescent = models.BooleanField()
    yearhipd = models.IntegerField(blank=True, null=True)
    yearhipdsince = models.IntegerField(blank=True, null=True)
    marsdennewsletter = models.BooleanField()
    yearadded = models.IntegerField(blank=True, null=True)
    usewhen = models.CharField(max_length=20, blank=True, null=True)
    url = models.CharField(max_length=150, blank=True, null=True)
    date_added = models.DateTimeField(blank=True, null=True)
    date_changed = models.DateTimeField(blank=True, null=True)
    ref_update_request = models.BooleanField(
        db_column="ref update request"
    )  # Field renamed to remove unsuitable characters.
    date_update_request = models.DateTimeField(
        db_column="date update request", blank=True, null=True
    )  # Field renamed to remove unsuitable characters.

    class Meta:
        managed = False
        db_table = "people"


class PeopleEthnicity(models.Model):
    person = models.CharField(primary_key=True, max_length=255)
    rank = models.IntegerField()
    ethnicity = models.CharField(max_length=255)
    date_lastchange = models.DateTimeField(blank=True, null=True)
    who = models.CharField(max_length=255, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "people-ethnicity"
        unique_together = (("person", "rank"),)


class PeopleIwi(models.Model):
    person = models.CharField(primary_key=True, max_length=255)
    rank = models.IntegerField()
    iwi = models.CharField(max_length=255, blank=True, null=True)
    date_lastchange = models.DateTimeField(blank=True, null=True)
    who = models.CharField(max_length=255, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "people-iwi"
        unique_together = (("person", "rank"),)


class ProposalFull(models.Model):
    proposal = models.CharField(primary_key=True, max_length=10)
    principal = models.CharField(max_length=7, blank=True, null=True)
    coordinator = models.CharField(max_length=7, blank=True, null=True)
    project = models.TextField(blank=True, null=True)
    decision = models.CharField(max_length=3, blank=True, null=True)
    active = models.BooleanField()
    panels = models.CharField(max_length=30, blank=True, null=True)
    fundsrequested = models.DecimalField(max_digits=15, decimal_places=2, blank=True, null=True)
    notation = models.TextField(blank=True, null=True)
    rcc = models.FloatField(blank=True, null=True)
    category = models.CharField(max_length=2, blank=True, null=True)
    keywords = models.CharField(max_length=255, blank=True, null=True)
    fund = models.CharField(max_length=4, blank=True, null=True)
    abstract = models.TextField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = "proposal_full"


class ProposalFullTeam(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    period = models.IntegerField(blank=True, null=True)
    code = models.IntegerField(blank=True, null=True)
    person = models.CharField(max_length=7, blank=True, null=True)
    role = models.CharField(max_length=2, blank=True, null=True)
    postdoc = models.BooleanField()
    fte = models.FloatField(blank=True, null=True)
    recno = models.AutoField(primary_key=True)

    class Meta:
        managed = False
        db_table = "proposal_full_team"


class ProposalMaster(models.Model):
    proposal = models.CharField(primary_key=True, max_length=10)
    year = models.CharField(max_length=4, blank=True, null=True)
    source = models.CharField(max_length=3, blank=True, null=True)
    number = models.CharField(max_length=3, blank=True, null=True)
    coordinator = models.CharField(max_length=7, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "proposal_master"


class ProposalPrelimTeam(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    code = models.IntegerField(blank=True, null=True)
    person = models.CharField(max_length=7, blank=True, null=True)
    role = models.CharField(max_length=2, blank=True, null=True)
    postdoc = models.BooleanField()
    fte = models.FloatField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = "proposal_prelim_team"
        unique_together = (("proposal", "code"),)


class ProposalPreliminary(models.Model):
    proposal = models.CharField(primary_key=True, max_length=10)
    principal = models.CharField(max_length=7, blank=True, null=True)
    coordinator = models.CharField(max_length=7, blank=True, null=True)
    project = models.TextField(blank=True, null=True)
    decision = models.CharField(max_length=3, blank=True, null=True)
    active = models.BooleanField()
    panels = models.CharField(max_length=30, blank=True, null=True)
    rcc = models.IntegerField(blank=True, null=True)
    category = models.CharField(max_length=2, blank=True, null=True)
    keywords = models.CharField(max_length=255, blank=True, null=True)
    quartile = models.CharField(max_length=50, blank=True, null=True)
    summary = models.TextField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = "proposal_preliminary"


class Publication(models.Model):
    pid = models.IntegerField(primary_key=True)
    rsnzref = models.IntegerField(blank=True, null=True)
    contract = models.CharField(max_length=14, blank=True, null=True)
    pstatus = models.CharField(max_length=3, blank=True, null=True)
    pstatus_date = models.DateField(blank=True, null=True)
    ptype = models.CharField(max_length=2, blank=True, null=True)
    title = models.CharField(max_length=255, blank=True, null=True)
    title2 = models.CharField(max_length=100, blank=True, null=True)
    host = models.CharField(max_length=100, blank=True, null=True)
    journal = models.CharField(max_length=100, blank=True, null=True)
    publisher = models.CharField(max_length=100, blank=True, null=True)
    editor = models.CharField(max_length=100, blank=True, null=True)
    location = models.CharField(max_length=60, blank=True, null=True)
    url = models.CharField(max_length=150, blank=True, null=True)
    volume = models.CharField(max_length=10, blank=True, null=True)
    yearref = models.IntegerField(blank=True, null=True)
    pageref = models.CharField(max_length=14, blank=True, null=True)
    hostref = models.CharField(max_length=10, blank=True, null=True)
    citations = models.IntegerField(blank=True, null=True)
    citationsdate = models.DateTimeField(blank=True, null=True)
    abstract = models.TextField(blank=True, null=True)
    uid = models.CharField(max_length=9, blank=True, null=True)
    lastupdate = models.DateTimeField(blank=True, null=True)
    impactfactor = models.IntegerField(blank=True, null=True)
    impactyear = models.IntegerField(blank=True, null=True)
    xcr = models.FloatField(blank=True, null=True)
    isi_loc = models.CharField(max_length=50, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "publication"


class PublicationStatus(models.Model):
    ptype = models.CharField(primary_key=True, max_length=2)
    pstatus = models.CharField(max_length=3)
    description = models.CharField(max_length=100, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "publication_status"
        unique_together = (("ptype", "pstatus"),)


class PublicationType(models.Model):
    ptype = models.CharField(primary_key=True, max_length=2)
    description = models.CharField(max_length=100, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "publication_type"


class RccContract(models.Model):
    contract = models.CharField(max_length=14, blank=True, null=True)
    rcc = models.CharField(max_length=7, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "rcc_contract"


class RccFull(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    rcc = models.CharField(max_length=6, blank=True, null=True)
    recno = models.AutoField(primary_key=True)

    class Meta:
        managed = False
        db_table = "rcc_full"


class RccMaster(models.Model):
    rcc = models.CharField(primary_key=True, max_length=7)
    description = models.CharField(max_length=80, blank=True, null=True)
    source = models.CharField(max_length=255, blank=True, null=True)
    code = models.CharField(max_length=255, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "rcc_master"


class RccPeople(models.Model):
    person = models.CharField(max_length=7, blank=True, null=True)
    rcc = models.CharField(max_length=6, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "rcc_people"


class RccPreliminary(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    rcc = models.CharField(max_length=6, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "rcc_preliminary"


class Referees(models.Model):
    proposal = models.CharField(max_length=10, blank=True, null=True)
    referee = models.CharField(max_length=7, blank=True, null=True)
    documents = models.DateTimeField(blank=True, null=True)
    code = models.IntegerField(blank=True, null=True)
    response = models.CharField(max_length=12, blank=True, null=True)
    ic = models.BooleanField()
    email = models.BooleanField()
    duedate = models.DateTimeField(blank=True, null=True)
    gradea = models.DecimalField(max_digits=2, decimal_places=1, blank=True, null=True)
    gradeb = models.DecimalField(max_digits=2, decimal_places=1, blank=True, null=True)
    emailsent = models.BooleanField()
    post = models.BooleanField()
    appresponse = models.CharField(max_length=1, blank=True, null=True)
    acknowledged = models.CharField(max_length=1, blank=True, null=True)
    url = models.CharField(max_length=100, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "referees"


class SeoMaster(models.Model):
    seo = models.CharField(primary_key=True, max_length=255)
    description = models.CharField(max_length=150, blank=True, null=True)
    source = models.CharField(max_length=255, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "seo_master"


class Source(models.Model):
    source = models.CharField(primary_key=True, max_length=3)
    isactive = models.BooleanField()
    institution = models.CharField(max_length=60, blank=True, null=True)
    legalname = models.CharField(max_length=255, blank=True, null=True)
    altname = models.CharField(max_length=100, blank=True, null=True)
    grid = models.CharField(max_length=15, blank=True, null=True)
    coordinator = models.CharField(max_length=7, blank=True, null=True)
    address = models.TextField(blank=True, null=True)
    notes = models.TextField(blank=True, null=True)
    lastregistration = models.IntegerField(blank=True, null=True)
    generatefrom = models.IntegerField(blank=True, null=True)
    generateto = models.IntegerField(blank=True, null=True)
    contractno = models.IntegerField(blank=True, null=True)
    cyear = models.IntegerField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = "source"


class System(models.Model):
    fldid = models.CharField(unique=True, max_length=12)
    fldtype = models.CharField(max_length=10)
    fldvalue = models.CharField(max_length=255, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "system"


class ToaMaster(models.Model):
    toa = models.CharField(max_length=255, blank=True, null=True)
    description = models.CharField(max_length=255, blank=True, null=True)
    source = models.CharField(max_length=255, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "toa_master"


class Visionmatauranga(models.Model):
    id = models.CharField(primary_key=True, max_length=10)
    innovation = models.BooleanField()
    taiao = models.BooleanField()
    hauora = models.BooleanField()
    matauranga = models.BooleanField()

    class Meta:
        managed = False
        db_table = "visionmatauranga"


class Author(models.Model):
    pid = models.IntegerField()
    person = models.CharField(max_length=7)
    seq = models.IntegerField(blank=True, null=True)
    name = models.CharField(max_length=50, blank=True, null=True)
    surname = models.CharField(max_length=40, blank=True, null=True)
    firstname = models.CharField(max_length=50, blank=True, null=True)
    initials = models.CharField(max_length=15, blank=True, null=True)
    isi_loc = models.CharField(max_length=50, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "author"
