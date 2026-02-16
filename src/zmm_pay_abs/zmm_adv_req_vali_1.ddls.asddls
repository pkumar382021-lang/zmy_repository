@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'advance tab sum for RA bill advance'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_ADV_REQ_VALI_1 as select from ZMM_ADV_REQ_VALI as a1
inner join zmmt_scp_rab_ad1 as A2 on a1.ra_bill_no = A2.ra_bill_no
{
    key a1. ra_bill_no,
case
  when instr( a1.ra_bill_no, '/' ) > 0
  then substring(
         a1.ra_bill_no,
         instr( a1.ra_bill_no, '/' ) + 1,
         length( a1.ra_bill_no ) - instr( a1.ra_bill_no , '/' )
       )
  else ''
end as ebeln,
    A2.adv_type,
//   cast(sum(A3.tot_req_amt) as abap.dec( 23, 2 )) as tot_req_amt_paid,
    cast(sum(A2.tot_req_amt) as abap.dec( 23, 2 )) as tot_adv_paid
//    case A2.adv_type
//    when 'ADMO'
//    then cast(sum(A2.tot_req_amt) as abap.dec( 23, 2 ))
//    else 0.00
//    end as tot_adv_mob_adv
    
//    case A2.adv_type
//    when 'ADMT'
//    then cast(sum(A2.tot_req_amt) as abap.dec( 23, 2 ))
//    else 0.00
//    end as tot_adv_mat_adv,
//    
//    case A2.adv_type
//    when 'ADWD'
//    then cast(sum(A2.tot_req_amt) as abap.dec( 23, 2 ))
//    else 0.00
//    end as tot_adv_adoc_adv
}
group by
a1.ra_bill_no,
A2.adv_type
