@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Condition Ratio'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_COND_RATIO1 as select from I_TaxCodeRate as a1

{
key a1.TaxCode,
sum(a1.ConditionRateRatio) as ConditionRateRatio
}
group by
a1.TaxCode
