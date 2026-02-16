@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for Sum of prev values of rabill'
define root view entity ZMM_RABILL_PREV_SUM1
  as select from ZMM_RABILL_PREV_SUM
{
  key Ebeln,
  key Ebelp,
  key Zsrno,
      @Semantics.quantity.unitOfMeasure: 'uom'
      sum(ThisAct) as ThisAct,
        @Semantics.amount.currencyCode : 'zcurr'
       sum(ThisAmt) as ThisAmt,
      uom,
      zcurr,
      DelFlag
}
group by
  Ebeln,
  Ebelp,
  Zsrno,
  uom,
  zcurr,
  DelFlag
