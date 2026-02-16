@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'tax code Percentage'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_TAX_CODE_PER as select from  I_TaxCodeRate as a
{
key a.TaxCode,
    a.VATConditionType,
    a.ConditionRateRatio
}
where a.VATConditionType = 'JICG' or a.VATConditionType = 'JISG' or a.VATConditionType = 'JIIG'
or a.VATConditionType = 'JICN' or a.VATConditionType = 'JISN'  or a.VATConditionType = 'JIIN' 
