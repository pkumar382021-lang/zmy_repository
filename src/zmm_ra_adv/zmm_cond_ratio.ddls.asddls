@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Condition ration amount'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_COND_RATIO as select from I_PurchaseOrderItemAPI01 as a1
left outer join ZMM_COND_RATIO1  as a2 on a1.TaxCode = a2.TaxCode
{
key a1.PurchaseOrder,
a2.TaxCode,
a2.ConditionRateRatio as ConditionRateRatio
}
group by
a1.PurchaseOrder,
a2.TaxCode,
a2.ConditionRateRatio
