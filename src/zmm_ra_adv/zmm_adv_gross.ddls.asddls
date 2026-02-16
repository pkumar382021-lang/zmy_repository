@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sum of advacne Gross amount'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_ADV_gross as select from zmmt_scp_rab_ad1 as a1
{
key a1.ebeln,
sum(a1.tot_req_amt) as amount,
sum(a1.tot_adv) as tot_adv
}
group by
a1.ebeln
