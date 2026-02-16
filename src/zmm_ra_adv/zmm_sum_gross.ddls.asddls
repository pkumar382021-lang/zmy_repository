@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sum of Gross amount'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_SUM_GROSS as select from I_PurchaseOrderItemAPI01 as a1
{
key a1.PurchaseOrder,
a1.DocumentCurrency,
 @Semantics.amount.currencyCode: 'DocumentCurrency'
sum(a1.GrossAmount) as GrossAmount
}
group by
a1.PurchaseOrder,
a1.DocumentCurrency
