@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Union Fetch Rabill No for Adv&Rec'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_RABILL_PAY_ABSTRACT_RABIL2
  as select from ZMM_RABILL_PAY_ABSTRACT_RABILL
{
  key RabillNo,
      Ebeln,
      RaBillFrom,
      RaBillTo,
      inv_num,
      inv_date

}
group by
  RabillNo,
  Ebeln,
  RaBillFrom,
  RaBillTo,
  inv_num,
  inv_date

union select from ZMM_RABILL_PAY_ABSTRACT_RABIL1
{
  key RaBillNo,
      Ebeln,
      RaBillFrom,
      RaBillTo,
      inv_num,
      inv_date

}
group by
  RaBillNo,
  Ebeln,
  RaBillFrom,
  RaBillTo,
  inv_num,
  inv_date
