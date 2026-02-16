@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sum of advacne Gross amount'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_ADV_REQ_VALI_2 as select from zmmt_scp_rab_ad1 as a1

{
key a1.ebeln,
a1.adv_type,
cast(sum(a1.tot_req_amt) as abap.dec( 23, 2 )) as tot_req_amt
} where a1.adv_type = 'ADMO' or a1.adv_type = 'ADMT' or a1.adv_type = 'ADWD'
group by
a1.ebeln,
a1.adv_type
