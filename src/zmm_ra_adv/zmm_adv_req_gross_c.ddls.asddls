@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Header Gross amount calculations'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_ADV_REQ_GROSS_C
  as select from    I_PurchaseOrderAPI01 as a1
    left outer join ZMM_SUM_GROSS        as a2 on a1.PurchaseOrder = a2.PurchaseOrder
  //left outer join  ZMM_COND_RATIO as a3 on a2.TaxCode = a3.TaxCode
    left outer join ZMM_ADV_gross        as a4 on a1.PurchaseOrder = a4.ebeln


{
  key a1.PurchaseOrder,
      a1.DocumentCurrency,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      sum(a2.GrossAmount)                                                                                                      as ZWOGROSS,
      sum(a4.amount)                                                                                                           as ZADVTAM,
      (coalesce(cast(sum(a2.GrossAmount) as abap.dec( 13, 2 )) , 0) - coalesce(cast(sum(a4.amount) as abap.dec( 13, 2 )), 0) ) as ZADVREM,
      (  cast(sum(a2.GrossAmount) as abap.dec( 13, 2 )) * cast(a1.YY1_AdhocAdvance1_PDH as abap.dec( 13, 2 )) / 100 )          as ZADHAMT,
      (  cast(sum(a2.GrossAmount) as abap.dec( 13, 2 )) * cast(a1.YY1_MobilisationAdvan2_PDH as abap.dec( 13, 2 )) / 100 )     as ZMOBAMT
}
group by
  a1.PurchaseOrder,
  a1.DocumentCurrency,
  a1.YY1_AdhocAdvance1_PDH,
  a1.YY1_MobilisationAdvan2_PDH
