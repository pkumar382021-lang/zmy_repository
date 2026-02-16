@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Header data for rabill advance'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMMT_SCP_RAB_ADV_HEADER_CDS1
  as select from    I_PurchaseOrderAPI01         as a1
    left outer join I_PurchaseOrderItemAPI01     as a2  on  a1.PurchaseOrder                  = a2.PurchaseOrder
                                                        and a2.PurchasingDocumentDeletionCode = ''
    left outer join I_Supplier                   as a3  on a1.Supplier = a3.Supplier
    left outer join I_PlantStdVH                 as a4  on a2.Plant = a4.Plant
    left outer join I_PurchasingDocumentTypeText as a5  on  a1.PurchaseOrderType          =  a5.PurchasingDocumentType
                                                        and a5.PurchasingDocumentCategory <> 'B'
    left outer join zmmt_scp_tnc1                as a6  on a1.PurchaseOrder = a6.ebeln
  //    left outer join ZMM_ADV_REQ_GROSS_C as a7 on a1.PurchaseOrder = a7.PurchaseOrder
    left outer join I_CompanyCode                as a8  on a1.CompanyCode = a8.CompanyCode
  //    left outer join I_TaxCodeRate as A7 on a2.TaxCode = A7.TaxCode
  //    left outer join zmmt_scp_rab_ad1 as a8 on a1.PurchaseOrder = a8.ebeln
  //      left outer join  I_TaxCodeRate as a9 on a2.TaxCode = a9.TaxCode
    left outer join ZMM_ADV_REQ_GROSS_C          as a9  on a1.PurchaseOrder = a9.PurchaseOrder
    left outer join ZMM_COND_RATIO               as a10 on a1.PurchaseOrder = a10.PurchaseOrder
    left outer join ZMM_RAB_ADV_NO               as a11 on a11.Ebeln = a1.PurchaseOrder

{
  key a1.PurchaseOrder,
      a1.PurchaseOrderType,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      a1.PurgReleaseTimeTotalAmount                                                                                                                    as NetAmt,
      a1.DocumentCurrency,
  
      a1.YY1_AdhocAdvance_PDH,
      a1.YY1_SecuredMaterialAdv_PDH,
      a1.YY1_MobilisationAdvanc_PDH,

      a1.ReleaseIsNotCompleted,
      a2.Plant,
      a1.CompanyCode,
      a3.Supplier,
      a3.SupplierName,
      a4.PlantName,
      a5.PurchasingDocumentTypeName,
      a6.zwo_desc                                                                                                                                      as ZwoDesc,
      //      @Semantics.amount.currencyCode: 'DocumentCurrency'
      //      a7.ZWOGROSS,
      //      a7.ZWOTAX,
      //      a7.ZWOTOT,
      //      a7.ZADVTAM,
      //      a7.ZADVREM,
      //      a7.ZADHAMT,
      //      a7.ZMOBAMT,
      //      a7.tax_code,
      //      a7.tax_code_rate,
      a8.CompanyCodeName,
      //      sum(a2.GrossAmount) as ZWOGROSS,
      //    ( cast(sum(a2.GrossAmount) as abap.dec( 13, 2 )) * cast(sum(A7.ConditionRateRatio) as abap.dec( 13, 2 ))  / 100 ) as ZWOTAX,
      //    ( cast(sum(a2.GrossAmount) as abap.dec( 13,2 )) + ( cast(sum(a2.GrossAmount) as abap.dec( 13, 2 )) * cast(sum(A7.ConditionRateRatio) as abap.dec( 13, 2 ))  / 100 )) as  ZWOTOT,
      //
      //      sum(a8.tot_adv) as ZADVTAM,
      //     (cast(sum(a2.GrossAmount) as abap.dec( 13, 2 )) - cast(sum(a8.tot_adv) as abap.dec( 13, 2 )) ) as ZADVREM,
      //   (  cast(sum(a2.GrossAmount) as abap.dec( 13, 2 )) * cast(a1.YY1_AdhocAdvance1_PDH as abap.dec( 13, 2 )) ) as ZADHAMT,
      //   (  cast(sum(a2.GrossAmount) as abap.dec( 13, 2 )) * cast(a1.YY1_MobilisationAdvan2_PDH as abap.dec( 13, 2 )) ) as ZMOBAMT,
      //            a9.TaxCode as tax_code,
      //         sum(a9.ConditionRateRatio) as tax_code_rate
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      a9.ZWOGROSS,
      a9.ZADVTAM,
      a9.ZADVREM,
      a9.ZADHAMT,
      a9.ZMOBAMT,
      ( coalesce(cast(a9.ZWOGROSS as abap.dec( 13, 2 )) , 0) * coalesce(cast(a10.ConditionRateRatio as abap.dec( 13, 2 )) , 0)  / 100 )                as ZWOTAX,
      ( cast(a9.ZWOGROSS as abap.dec( 13,2 )) + ( cast(a9.ZWOGROSS as abap.dec( 13, 2 )) * cast(a10.ConditionRateRatio as abap.dec( 13, 2 ))  / 100 )) as ZWOTOT,
      a10.TaxCode,
      ( a11.Rcount + 1 )                                                                                                                               as rcount,
      a10.ConditionRateRatio

}
where
      a2.Plant    <> ''
  and a5.Language =  'E'
group by
  a1.PurchaseOrder,
  a1.PurchaseOrderType,
  a1.PurgReleaseTimeTotalAmount,
  a1.DocumentCurrency,
  a2.Plant,
  a3.Supplier,
  a4.PlantName,
  a5.PurchasingDocumentTypeName,
  a3.SupplierName,
  a6.zwo_desc,
  a1.CompanyCode,
  a8.CompanyCodeName,
  a9.ZWOGROSS,
  a9.ZADVTAM,
  a9.ZADVREM,
  a9.ZADHAMT,
  a9.ZMOBAMT,
  a10.ConditionRateRatio,
  a10.TaxCode,
  a11.Rcount,
  a1.YY1_AdhocAdvance_PDH,
  a1.YY1_SecuredMaterialAdv_PDH,
  a1.YY1_MobilisationAdvanc_PDH,
  a1.ReleaseIsNotCompleted
