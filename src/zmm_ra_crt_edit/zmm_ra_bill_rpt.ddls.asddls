@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for RA Bill report'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_RA_BILL_RPT
  as select from    zmmt_scp_rabill1       as a1
    left outer join ZMM_RA_RPT_PO_DET      as A2 on  a1.ebeln = A2.PurchaseOrder
                                                 and a1.ebelp = A2.PurchaseOrderItem
    left outer join I_ServiceEntrySheetAPI01 as a3 on a1.ra_bill_no = a3.ServiceEntrySheetName

{
      @EndUserText.label: 'RA Bill Number'
  key a1.ra_bill_no        as RaBillNo,

      @EndUserText.label: 'WO Number'
  key a1.ebeln             as Ebeln,

      @EndUserText.label: 'WO Main Line '
  key a1.ebelp             as Ebelp,

      @EndUserText.label: 'Sub Line '
  key a1.zsrno             as Zsrno,

      @EndUserText.label: 'Plant'
      A2.Plant,

      @EndUserText.label: 'Project Name'
      A2.PlantName,

      @EndUserText.label: 'Contractor'
      A2.Supplier,

      @EndUserText.label: 'Contractor  Name'
      A2.SupplierName,

      @EndUserText.label: 'Contractor PAN'
      A2.BusinessPartnerPanNumber,

      @EndUserText.label: 'Contractor GSTIN'
      A2.TaxNumber3,

      @EndUserText.label: 'Posting date'
      a1.post_date         as PostDate,

      @EndUserText.label: 'From Date'
      a1.ra_bill_from      as RaBillFrom,

      @EndUserText.label: 'To Date'
      a1.ra_bill_to        as RaBillTo,

      @EndUserText.label: 'Vendor Invoice Date'
      a1.inv_date          as InvDate,

      @EndUserText.label: 'Vendor Invoice No.'
      a1.inv_num           as InvNum,

      @EndUserText.label: 'Service Number'
      a1.material          as Material,

      @EndUserText.label: 'Service Text'
      A2.ProductDescription,

      @EndUserText.label: 'UoM'
      A2.BaseUnit,

      @EndUserText.label: 'RA Bill Number'
      A2.PurchaseOrderQuantityUnit,

      @EndUserText.label: 'WO Qty'
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      A2.OrderQuantity,

      @EndUserText.label: 'RA Bill Number'
      A2.DocumentCurrency,

      @EndUserText.label: 'WO Rate'
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      A2.NetPriceAmount,

      @EndUserText.label: 'WO Amount'
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      A2.GrossAmount,

      @EndUserText.label: 'Payment Term Name'
      a1.zpaymentterm      as Zpaymentterm,

      @EndUserText.label: 'Payment term Percentage'
      a1.zpaypc            as Zpaypc,

      @EndUserText.label: 'Payment term discription'
      a1.zpaydsc           as Zpaydsc,

      @EndUserText.label: 'Payment Term Rate'
      @Semantics.amount.currencyCode : 'zcurr'
      a1.zpayterm_rate     as ZpaytermRate,

      @EndUserText.label: 'Upto Previous Qty'
      @Semantics.quantity.unitOfMeasure : 'uom'
      a1.qty_deduct,

      @EndUserText.label: 'This Bill Qty Actual'
      @Semantics.quantity.unitOfMeasure : 'uom'
      a1.this_act          as THIS_ACT,

      @EndUserText.label: 'Up To Date Qty'
//      @Semantics.quantity.unitOfMeasure : 'uom'
      ( coalesce( cast(a1.qty_deduct as abap.dec( 13, 2 )) , 0 )  +  coalesce( cast(a1.this_act as abap.dec( 13, 2 )) , 0 ) )     as QTY_DEDUCT_UTD,

      @EndUserText.label: 'Upto Previous Amount'
      @Semantics.amount.currencyCode : 'zcurr'
      a1.upto_prev_amt     as UPTO_PREV_AMT,

      @EndUserText.label: 'This Bill Amount'
      @Semantics.amount.currencyCode : 'zcurr'
      a1.this_bill_amt     as THIS_BILL_AMT,

      @EndUserText.label: 'Upto Date Amount'
      @Semantics.amount.currencyCode : 'zcurr'
      a1.upto_date_amt     as UPTO_DATE_AMT,

      @EndUserText.label: 'Remarks'
      a1.remarks           as Remarks,

      @EndUserText.label: 'SES No'
      a3.ServiceEntrySheet as ses_no,

      @EndUserText.label: 'Final Bill'
      ''                   as final_bill,

      @EndUserText.label: 'Original WO No'
      A2.Original_wo_no                  as Original_wo_no,

      a1.zcurr             as Zcurr,
      a1.uom               as Uom



}
