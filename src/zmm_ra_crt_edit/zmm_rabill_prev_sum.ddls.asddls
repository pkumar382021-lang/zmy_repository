@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for Sum of prev values of rabill'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_RABILL_PREV_SUM
  as select from zmmt_scp_rabill1 as a
{
  key  a.ebeln              as Ebeln,
  key  a.ebelp              as Ebelp,
  key  a.zsrno              as Zsrno,
       @Semantics.quantity.unitOfMeasure: 'uom'
       //       sum(a.this_act) as ThisAct,
       sum(a.this_act)   as ThisAct,
       @Semantics.amount.currencyCode : 'zcurr'
       sum(a.this_bill_amt) as ThisAmt,
       a.uom,
       a.zcurr,
       a.del_flag           as DelFlag
}
where
  ebeln <> ''
group by
  a.ebeln,
  a.ebelp,
  a.uom,
  a.zcurr,
  a.zsrno ,
  a.del_flag

union select from ZMM_RABILL_DETAIL
{
  key Ebeln,
  key Ebelp,
  key Zsrno              as Zsrno,
      sum(ThisAct) as ThisAct,
    
      sum(ThisAmt) as ThisAmt,
      uom,
      zcurr,
      DelFlag
}
where
  Ebeln <> ''
group by
  Ebeln,
  Ebelp,
  Zsrno ,
  uom,
  zcurr,
  DelFlag
