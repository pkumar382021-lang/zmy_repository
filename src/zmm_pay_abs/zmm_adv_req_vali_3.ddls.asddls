@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sum of advacne Gross amount'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_ADV_REQ_VALI_3 
as select from ZMM_ADV_REQ_VALI_2 as a1
left outer join ZMM_ADV_REQ_VALI_1 as a2 on a1.ebeln = a2.ebeln and a1.adv_type = a2.adv_type

//as select from ZMM_ADV_REQ_VALI_1 as a1
//inner join ZMM_ADV_REQ_VALI_2 as a2 on a1.ebeln = a2.ebeln and a1.adv_type = a2.adv_type
{
key a1.ebeln,
key a1.adv_type,
case a1.adv_type
when 'ADMO'
then 'REMB'
when 'ADMT'
then 'REMT'
when 'ADWD'
then 'REWD'
end as item_code,
a1.tot_req_amt,
a2.tot_adv_paid

}
