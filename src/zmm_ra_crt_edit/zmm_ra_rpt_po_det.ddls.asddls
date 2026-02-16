@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Po details for RA BILL Report'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_RA_RPT_PO_DET
  as select from    I_PurchaseOrderAPI01     as A1
    left outer join I_PurchaseOrderItemAPI01 as a2 on A1.PurchaseOrder = a2.PurchaseOrder
    left outer join I_Plant                  as a3 on a2.Plant = a3.Plant
    left outer join I_Supplier               as a4 on A1.Supplier = a4.Supplier
    left outer join I_ProductDescription     as a5 on  a2.Material = a5.Product
                                                   and a5.Language = 'E'
{
  key A1.PurchaseOrder,
  key a2.PurchaseOrderItem,
      a2.Plant,
      a2.Material,
      a3.PlantName,
      A1.Supplier,
      a4.SupplierName,
      a4.BusinessPartnerPanNumber,
      a4.TaxNumber3,
      a5.ProductDescription,
      a2.BaseUnit,
      a2.PurchaseOrderQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      a2.OrderQuantity,
      a2.DocumentCurrency,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      a2.NetPriceAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      a2.GrossAmount,
      A1.YY1_OriginalContractNo_PDH as Original_wo_no
}
