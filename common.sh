#!/usr/bin/env bash

DBUSER=rfda
if [ ! -S /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGOPTIONS='--client-min-messages=warning'
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER
export APP=stage
export PROPOSAL_MASTER=fm.proposal_master

function has_table() {
  psql -XSn10ztq -c "SELECT 1 FROM \"${SCHEMA}\".\"$1\" LIMIT 0" >&/dev/null && echo "*** \"${SCHEMA}\".\"$1\""; return $?
}

function has_column() {
  psql -XSn10ztq -c "SELECT \"$2\" FROM \"${SCHEMA}\".\"$1\" LIMIT 0" >&/dev/null && echo "*** \"${SCHEMA}\".\"$1\".\"$2\""; return $?;
}



declare -A fund
fund["cor"]="CO:COR"
fund["fm"]="MF:MFP"
fund["rdf"]="RD:RDF"
fund["rf"]="RF:RFT"
fund["cow"]="CW:COW"
fund["cou"]="CU:COU"
fund["cop"]="CP:COP"
fund["coe"]="CE:COE"
fund["jcf"]="JC:JCF"
fund["jsp"]="JP:JSP"
fund["twn"]="TW:TWN"
fund["ddu"]="DU:DDU"
fund["eap"]="EA:EAP"
fund["cst"]="CT:CST"
fund["fri"]="FR:FRI"
fund["imf"]="IM:IMF"
fund["jvh"]="JH:JVH"
fund["chn"]="CN:CHN"
fund["irs"]="IR:IRS"
fund["frg"]="DE:FRG"
fund["kor"]="KR:KOR"
fund["ris"]="RI:RIS"
fund["sca"]="SC:SCA"
fund["eco"]="EC:ECO"
fund["spn"]="ES:SPN"
fund["dfg"]="GE:DFG"
fund["ist"]="IS:IST"
fund["brp"]="BR:BRP"
fund["icf"]="IC:ICF"
fund["csf"]="CS:CSF"
fund["trv"]="TR:TRV"
fund["iun"]="UN:IUN"
fund["000"]="00:000"
fund["hpe"]="HP:HPE"
fund["jgh"]="JG:JGH"
fund["ie-contracts"]="CA:CSG"
fund["ilf"]="IL:ILF"
fund["see"]="SE:SEE"
fund["jrp"]="JR:JRP"
fund["lea"]="LE:LEA"
fund["mwf"]="WF:MWF"
fund["mdf"]="FW:FWL"
IFS=':' read DEFAULT_FUND DEFAULT_FUND3 <<< "${fund["$SCHEMA"]}"
# DEFAULT_FUND="'${DEFAULT_FUND}'"
# DEFAULT_FUND3="'${DEFAULT_FUND3}'"

# case $SCHEMA in
#   'fm')
#     DEFAULT_FUND="'MF'"
#     ;;
#   'rdf')
#     DEFAULT_FUND="'RD'"
#     ;;
#   'rf')
#     DEFAULT_FUND="'RF'"
#     ;;
#   'mdf')
#     DEFAULT_FUND="'FW'"
#     ;;
#   'jcf')
#     DEFAULT_FUND="'JC'"
#     ;;
#   *)
#     DEFAULT_FUND=NULL
#     ;;
# esac
# export DEFAULT_FUND3=$(psql -0t -c "SELECT code3 FROM fund WHERE code=${DEFAULT_FUND} LIMIT 1")

# psql -XSn10ztq -c "ALTER ROLE rfda SET search_path='stage,\"$user\",public';"
# >&/dev/null && echo "*** \"${SCHEMA}\".\"$1\""; return $?
