@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tax Code Value help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMM_F4_TAXCODE
  as select distinct from    I_TaxCodeRate as a4
   
{
  key     a4.TaxCode                 as tax_code,
          sum(a4.ConditionRateRatio) as ConditionRateRatio
}
group by
  a4.TaxCode
