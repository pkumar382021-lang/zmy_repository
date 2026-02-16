@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sum of payment abs this bill'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_PAY_ABS_VAL as select from zmmt_scp_ra_payi as a1
left outer join ZMM_ADV_REQ_VALI_3 as a2 on a1.ebeln = a2.ebeln and a1.itm_code = a2.item_code
left outer join zmmt_scp_pa_mas1 as A3 on a1.itm_code = A3.itm_code
{
key a1.ebeln,
a1.itm_code,
A3.description,
a1.zcurr,
a2.tot_req_amt,
a2.tot_adv_paid,
@Semantics.amount.currencyCode : 'zcurr'
sum(a1.thisbill) as tot_recovered,
//(cast(a2.tot_adv_paid as abap.dec( 23, 2)) - cast(sum(a1.thisbill) as abap.dec( 23, 2 )) ) as tot_balance
(coalesce( cast(a2.tot_adv_paid as abap.dec( 23, 2)), 0 ) - coalesce( cast(sum(a1.thisbill) as abap.dec( 23, 2 )), 0 )) as tot_balance

} where a1.itm_code = 'REMB' or a1.itm_code = 'REMT' or a1.itm_code = 'REWD'
group by
a1.ebeln,
a1.zcurr,
a1.itm_code,
A3.description,
a2.tot_adv_paid, 
a2.tot_req_amt
