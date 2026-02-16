@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'CDS for RA Bill report'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_MM_RA_BILL_RPT000
  provider contract transactional_query
  as projection on ZMM_RA_BILL_RPT
  association [1..1] to ZMM_RA_BILL_RPT as _BaseEntity on  $projection.RaBillNo = _BaseEntity.RaBillNo
                                                       and $projection.Ebeln    = _BaseEntity.Ebeln
                                                       and $projection.Ebelp    = _BaseEntity.Ebelp
                                                       and $projection.Zsrno    = _BaseEntity.Zsrno
{
      @EndUserText: {
        label: 'RA Bill Number'
      }
  key RaBillNo,
      @EndUserText: {
        label: 'WO Number',
        quickInfo: 'Purchasing Document Number'
      }
  key Ebeln,
      @EndUserText: {
        label: 'WO Main Line',
        quickInfo: 'Item Number of Purchasing Document'
      }
  key Ebelp,
      @EndUserText: {
        label: 'Sub Line'
      }
  key Zsrno,
      @EndUserText: {
        label: 'Plant',
        quickInfo: 'Plant'
      }
      Plant,
      @EndUserText: {
        label: 'Project Name',
        quickInfo: 'Plant Name'
      }
      PlantName,
      @EndUserText: {
        label: 'Contractor',
        quickInfo: 'Supplier'
      }
      Supplier,
      @EndUserText: {
        label: 'Contractor Name',
        quickInfo: 'Name of Supplier'
      }
      SupplierName,
      @EndUserText: {
        label: 'Contractor PAN',
        quickInfo: 'Permanent Account Number'
      }
      BusinessPartnerPanNumber,
      @EndUserText: {
        label: 'Contractor GSTIN',
        quickInfo: 'Tax Number 3'
      }
      TaxNumber3,
      @EndUserText: {
        label: 'Posting date'
      }
      PostDate,
      @EndUserText: {
        label: 'From Date'
      }
      RaBillFrom,
      @EndUserText: {
        label: 'To Date'
      }
      RaBillTo,
      @EndUserText: {
        label: 'Vendor Invoice Date'
      }
      InvDate,
      @EndUserText: {
        label: 'Vendor Invoice No.'
      }
      InvNum,
      @EndUserText: {
        label: 'Service Number'
      }
      Material,
      @EndUserText: {
        label: 'Service Text',
        quickInfo: 'Product Description'
      }
      ProductDescription,
      @EndUserText: {
        label: 'UoM',
        quickInfo: 'Base Unit of Measure'
      }
      BaseUnit,
      @EndUserText: {
      //  Label: 'RA Bill Number',
         label: 'Purchase Order Unit of Measure',
        quickInfo: 'Purchase Order Unit of Measure'
      }
      PurchaseOrderQuantityUnit,
      @EndUserText: {
        label: 'WO Qty',
        quickInfo: 'Purchase Order Quantity'
      }
      @Semantics: {
        quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      }
      OrderQuantity,
      @EndUserText: {
      //   Label: 'RA Bill Number',
           label: 'Currency Key',

        quickInfo: 'Currency Key'
      }
      DocumentCurrency,
      @EndUserText: {
        label: 'WO Rate',
        quickInfo: 'Net Price in Purchasing Document (in Document Currency)'
      }
      @Semantics: {
        amount.currencyCode: 'DocumentCurrency'
      }
      NetPriceAmount,
      @EndUserText: {
        label: 'WO Amount',
        quickInfo: 'Gross order value in PO currency'
      }
      @Semantics: {
        amount.currencyCode: 'DocumentCurrency'
      }
      GrossAmount,
      @EndUserText: {
        label: 'Payment Term Name'
      }
      Zpaymentterm,
      @EndUserText: {
        label: 'Payment term Percentage'
      }
      Zpaypc,
      @EndUserText: {
        label: 'Payment term discription'
      }
      Zpaydsc,
      @EndUserText: {
        label: 'Payment Term Rate'
      }
      @Semantics: {
        amount.currencyCode: 'zcurr'
      }
      ZpaytermRate,
      @EndUserText: {
        label: 'Upto Previous Qty'
      }
      @Semantics: {
        quantity.unitOfMeasure: 'uom'
      }
      qty_deduct,
      @EndUserText: {
        label: 'This Bill Qty Actual'
      }
      @Semantics: {
        quantity.unitOfMeasure: 'uom'
      }
      THIS_ACT,
      @EndUserText: {
        label: 'Up To Date Qty'
      }
      QTY_DEDUCT_UTD,
      @EndUserText: {
        label: 'Upto Previous Amount'
      }
      @Semantics: {
        amount.currencyCode: 'zcurr'
      }
      UPTO_PREV_AMT,
      @EndUserText: {
        label: 'This Bill Amount'
      }
      @Semantics: {
        amount.currencyCode: 'zcurr'
      }
      THIS_BILL_AMT,
      @EndUserText: {
        label: 'Upto Date Amount'
      }
      @Semantics: {
        amount.currencyCode: 'zcurr'
      }
      UPTO_DATE_AMT,
      @EndUserText: {
        label: 'Remarks'
      }
      Remarks,
      @EndUserText: {
        label: 'SES No',
        quickInfo: 'Service Entry Sheet'
      }
      ses_no,
      @EndUserText: {
        label: 'Final Bill'
      }
      final_bill,
      @EndUserText: {
        label: 'Original WO No',
        quickInfo: 'Original Contract No'
      }
      Original_wo_no,
      @Semantics.currencyCode: true
      Zcurr,
      @Semantics.unitOfMeasure: true
      Uom,
      _BaseEntity
}
