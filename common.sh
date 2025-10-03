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
export ECHO=all

function has_table() {
  psql -XSn10ztq -c "SELECT 1 FROM \"${SCHEMA}\".\"$1\" LIMIT 0" >&/dev/null && echo "*** \"${SCHEMA}\".\"$1\""; return $?
}

function has_column() {
  psql -XSn10ztq -c "SELECT \"$2\" FROM \"${SCHEMA}\".\"$1\" LIMIT 0" >&/dev/null && echo "*** \"${SCHEMA}\".\"$1\".\"$2\""; return $?;
}

function fix_numbers() {
local table_name=$1
psql <<EOF
SET search_path TO stage,"\$user",public;
-- Fix ${table_name} numbers:
UPDATE "${table_name}" AS d
SET number=f.code||d.number 
FROM "fund" AS f 
WHERE d.fund_id=f.id AND d.number ~ '^-';
EOF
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
fund["cor24"]="CO:COR"
fund["fm24"]="MF:MFP"
fund["rdf24"]="RD:RDF"
fund["rf24"]="RF:RFT"
fund["cow24"]="CW:COW"
fund["cou24"]="CU:COU"
fund["cop24"]="CP:COP"
fund["coe24"]="CE:COE"
fund["jcf24"]="JC:JCF"
fund["jsp24"]="JP:JSP"
fund["twn24"]="TW:TWN"
fund["ddu24"]="DU:DDU"
fund["eap24"]="EA:EAP"
fund["cst24"]="CT:CST"
fund["fri24"]="FR:FRI"
fund["imf24"]="IM:IMF"
fund["jvh24"]="JH:JVH"
fund["chn24"]="CN:CHN"
fund["irs24"]="IR:IRS"
fund["frg24"]="DE:FRG"
fund["kor24"]="KR:KOR"
fund["ris24"]="RI:RIS"
fund["sca24"]="SC:SCA"
fund["eco24"]="EC:ECO"
fund["spn24"]="ES:SPN"
fund["dfg24"]="GE:DFG"
fund["ist24"]="IS:IST"
fund["brp24"]="BR:BRP"
fund["icf24"]="IC:ICF"
fund["csf24"]="CS:CSF"
fund["trv24"]="TR:TRV"
fund["iun24"]="UN:IUN"
fund["00024"]="00:000"
fund["hpe24"]="HP:HPE"
fund["jgh24"]="JG:JGH"
fund["ie-contracts24"]="CA:CSG"
fund["ilf24"]="IL:ILF"
fund["see24"]="SE:SEE"
fund["jrp24"]="JR:JRP"
fund["lea24"]="LE:LEA"
fund["mwf24"]="WF:MWF"
fund["mdf24"]="FW:FWL"
fund["cor25"]="CO:COR"
fund["fm25"]="MF:MFP"
fund["rdf25"]="RD:RDF"
fund["rf25"]="RF:RFT"
fund["rf23"]="RF:RFT"
fund["cow25"]="CW:COW"
fund["cou25"]="CU:COU"
fund["cop25"]="CP:COP"
fund["coe25"]="CE:COE"
fund["jcf25"]="JC:JCF"
fund["jsp25"]="JP:JSP"
fund["twn25"]="TW:TWN"
fund["ddu25"]="DU:DDU"
fund["eap25"]="EA:EAP"
fund["cst25"]="CT:CST"
fund["fri25"]="FR:FRI"
fund["imf25"]="IM:IMF"
fund["jvh25"]="JH:JVH"
fund["chn25"]="CN:CHN"
fund["irs25"]="IR:IRS"
fund["frg25"]="DE:FRG"
fund["kor25"]="KR:KOR"
fund["ris25"]="RI:RIS"
fund["sca25"]="SC:SCA"
fund["eco25"]="EC:ECO"
fund["spn25"]="ES:SPN"
fund["dfg25"]="GE:DFG"
fund["ist25"]="IS:IST"
fund["brp25"]="BR:BRP"
fund["icf25"]="IC:ICF"
fund["csf25"]="CS:CSF"
fund["trv25"]="TR:TRV"
fund["iun25"]="UN:IUN"
fund["00025"]="00:000"
fund["hpe25"]="HP:HPE"
fund["jgh25"]="JG:JGH"
fund["ie-contracts25"]="CA:CSG"
fund["ilf25"]="IL:ILF"
fund["see25"]="SE:SEE"
fund["jrp25"]="JR:JRP"
fund["lea25"]="LE:LEA"
fund["mwf25"]="WF:MWF"
fund["mdf25"]="FW:FWL"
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
