@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'With holding tax percentage'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZTAX_PER
//  as select distinct from I_ExtendedWhldgTaxCodeText as a1
//    left outer join       I_Extendedwhldgtaxcode     as a3 on  a3.WithholdingTaxType = a1.WithholdingTaxType
//                                                           and a3.WithholdingTaxCode = a1.WithholdingTaxCode
//    left outer join       I_SupplierWithHoldingTax   as a2 on a1.WithholdingTaxType = a2.WithholdingTaxType
//  //     left outer join IWHLGTAXTYPETX as a4 on a4.withholdingtaxtype = a1.WithholdingTaxType
////  left outer join I_WithholdingTaxType as a4 on a1.WithholdingTaxType = a4.WithholdingTaxType
//  // as A4 on a1.WithholdingTaxType = A4.WithholdingTaxType

as select distinct from  I_SupplierWithHoldingTax  as A1
left outer join I_Extendedwhldgtaxcode as a2 on A1.WithholdingTaxCode = a2.WithholdingTaxCode
left outer join  I_ExtendedWhldgTaxCodeText as a3 on a2.WithholdingTaxType = a3.WithholdingTaxType and
                                                            A1.WithholdingTaxCode = a3.WithholdingTaxCode

{
//  key a1.WithholdingTaxType,
//  key a1.WithholdingTaxCode,
//      a1.WhldgTaxCodeName,
//      a3.WithholdingTaxPercent,
//      a2.Supplier

key A1.WithholdingTaxType,
  key A1.WithholdingTaxCode,
        a3.WhldgTaxCodeName,
      a2.WithholdingTaxPercent,
      A1.Supplier


}
group by
A1.WithholdingTaxType,
  A1.WithholdingTaxCode,
        a3.WhldgTaxCodeName,
      a2.WithholdingTaxPercent,
      A1.Supplier
