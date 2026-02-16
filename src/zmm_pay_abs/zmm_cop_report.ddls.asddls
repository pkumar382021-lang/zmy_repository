@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'COP report'
@Metadata.ignorePropagatedAnnotations: true
define root view entity zmm_cop_report
  as select from    zmmt_scp_pa_h1       as a1
    left outer join I_PurchaseOrderAPI01 as a2 on a1.ebeln = a2.PurchaseOrder
    left outer join zmmt_scp_ra_payi     as a3 on a1.ra_bill_no = a3.ra_bill_no
    left outer join I_JournalEntry as a4 on a1.ra_bill_no = a4.AccountingDocumentHeaderText and a4.AccountingDocumentType = 'RT' and  a4.IsReversal = '' and a4.IsReversed = ''
    left outer join I_JournalEntry as a5 on a1.ra_bill_no = a5.AccountingDocumentHeaderText and a5.AccountingDocumentType = 'KZ' and  a5.IsReversal = '' and a5.IsReversed = ''
    left outer join I_JournalEntry as a6 on a1.ra_bill_no = a6.AccountingDocumentHeaderText and a6.AccountingDocumentType = 'KA' and  a6.IsReversal = '' and a6.IsReversed = ''
//    left outer join I_Supplierinvoice    as a4 on a1.ra_bill_no = a4.DocumentHeaderText and a4.ReverseDocument = ''


{
         @EndUserText.label : 'RA Bill Number'
  key    a1.ra_bill_no     as RaBillNo,
         @EndUserText.label : 'SAP Work Order No '
  key    a1.ebeln          as Ebeln,
         a1.wekrs          as Wekrs,
         @EndUserText.label : 'Plant Name'
         a1.zplant_name    as ZplantName,
         a1.lifnr          as Lifnr,
         @EndUserText.label : 'Supplier Name'
         a1.zsupplier_name as ZsupplierName,
         @EndUserText.label : 'PAN'
         a1.pan            as Pan,
         @EndUserText.label : 'GSTIN'
         a1.gstin          as Gstin,
         @EndUserText.label : 'Original Work Order No'
         a2.YY1_OriginalContractNo_PDH,
         @EndUserText.label : 'Bill Type'
         a1.billtype       as Billtype,
         @EndUserText.label : 'Approval Status'
         a1.appr5          as Appr5,
         @EndUserText.label : 'Invoice Number'
         a1.vendor_invoice as VendorInvoice,
         @EndUserText.label : 'Invoice Date'
         a1.bill_date      as BillDate,
         @EndUserText.label : 'Posting Date'
         a1.post_date      as PostDate,
         @EndUserText.label : 'Billing Period From'
         a1.ra_bill_from   as RaBillFrom,
         @EndUserText.label : 'Billing Period To'
         a1.ra_bill_to     as RaBillTo,
         a3.zcurr,
         @EndUserText.label : 'Basic Work Done Amount'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'GTBQ'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as basic_work_amt,

         @EndUserText.label : 'CGST @ %'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'CGST'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as CGST,

         @EndUserText.label : 'SGST @ %'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'SGST'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as SGST,

         @EndUserText.label : 'IGST @ %'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'IGST'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as IGST,

         @EndUserText.label : 'Total Work Done (Incl GST)'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'TOTA'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as TotWorkDone,

         @EndUserText.label : 'Mobilisation Advance'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'ADMO'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as MobAdv,

         @EndUserText.label : 'Recovery of Mobilization Advance'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'REMB'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as RecMob,

         @EndUserText.label : 'Material Advance'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'ADMT'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as MatAdv,

         @EndUserText.label : 'Recovery Of Material Advance'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'REMT'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as RecMat,

         @EndUserText.label : 'ADHOC Advance'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'ADWD'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as ADHAdv,

         @EndUserText.label : 'Recovery Of ADHOC Advance'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'REWD'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as RecADHAdv,

         @EndUserText.label : 'Total Advaces AB35(B)'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'TOTB'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as TotAdv,


         @EndUserText.label : 'Total Recoveries'
         //         @Semantics.amount.currencyCode : 'zcurr'
         coalesce(sum(case
         when a3.itm_code = 'REMB'
         then cast(a3.thisbill as abap.dec( 15, 2 ))
         else cast('0' as abap.dec( 15, 2 ))
         end ) , 0 )
         +

            coalesce(sum(case
         when a3.itm_code = 'REMT'
         then cast(a3.thisbill as abap.dec( 15, 2 ))
         else cast('0' as abap.dec( 15, 2 ))
         end ) , 0 )

         +

                    coalesce(sum(case
         when a3.itm_code = 'REWD'
         then cast(a3.thisbill as abap.dec( 15, 2 ))
         else cast('0' as abap.dec( 15, 2 ))
         end ) , 0 )

                           as TotRec,

         @EndUserText.label : 'Hold - Retention Money @ %'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'REWO'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as HoldRet,

         @EndUserText.label : 'Release -Hold Retention Money'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'RERT'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as RelHoldRet,

         @EndUserText.label : 'Hold - Against PBG'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'EXRH'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as HoldAgainst,

         @EndUserText.label : 'Release - Hold For PBG'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'EXRR'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as RelHold,

         @EndUserText.label : 'Hold - For Quality'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'GSTD'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as HoldQuality,

         @EndUserText.label : 'Release -Hold For Quality'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'GSTR'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as RelHoldQuality,

         @EndUserText.label : 'Hold - Milestone'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'GSTH'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as HoldMile,

         @EndUserText.label : 'Release - Hold Milestone'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'GSTP'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as RelHoldMile,

         @EndUserText.label : 'Hold - Miscellaneous / Other'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'TSDH'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as HoldMisc,

         @EndUserText.label : 'Release - Hold Miscellaneous/Other'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'TSDR'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as RelHoldMisc,

         @EndUserText.label : 'Hold - Safety /Compliance'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'OTH1'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as HoldSafety,

         @EndUserText.label : 'Release - Hold Safety /Compliance'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'OTR1'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as RelHoldSafety,

         @EndUserText.label : 'Hold - Electricity Charges'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'OTH2'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as HoldElecCharges,

         @EndUserText.label : 'Release - Hold Electricity Charges'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'OTR2'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as RelHoldElecCharges,

         @EndUserText.label : 'Hold - Water Charges'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'GSTS'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as HoldWaterCharges,

         @EndUserText.label : 'Release - Hold - Water Charges'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'GSTW'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as RelHoldWaterCharges,


         @EndUserText.label : 'Total Hold Amount'
         coalesce(sum(case
         when a3.itm_code = 'REWO'
         then cast(a3.thisbill as abap.dec( 15, 2 ))
         else cast('0' as abap.dec( 15, 2 ))
         end ) , 0 )
         +

           coalesce(sum(case
         when a3.itm_code = 'EXRH'
         then cast(a3.thisbill as abap.dec( 15, 2 ))
         else cast('0' as abap.dec( 15, 2 ))
         end ) , 0 )

         +

                   coalesce(sum(case
         when a3.itm_code = 'GSTD'
         then cast(a3.thisbill as abap.dec( 15, 2 ))
         else cast('0' as abap.dec( 15, 2 ))
         end ) , 0 )


         +

                           coalesce(sum(case
         when a3.itm_code = 'GSTH'
         then cast(a3.thisbill as abap.dec( 15, 2 ))
         else cast('0' as abap.dec( 15, 2 ))
         end ) , 0 )


                +

                           coalesce(sum(case
         when a3.itm_code = 'TSDH'
         then cast(a3.thisbill as abap.dec( 15, 2 ))
         else cast('0' as abap.dec( 15, 2 ))
         end ) , 0 )

                +

                           coalesce(sum(case
         when a3.itm_code = 'OTH1'
         then cast(a3.thisbill as abap.dec( 15, 2 ))
         else cast('0' as abap.dec( 15, 2 ))
         end ) , 0 )

                +

                           coalesce(sum(case
         when a3.itm_code = 'OTH2'
         then cast(a3.thisbill as abap.dec( 15, 2 ))
         else cast('0' as abap.dec( 15, 2 ))
         end ) , 0 )

                +

                           coalesce(sum(case
         when a3.itm_code = 'GSTS'
         then cast(a3.thisbill as abap.dec( 15, 2 ))
         else cast('0' as abap.dec( 15, 2 ))
         end ) , 0 )

                           as TotHoldAmount,


         @EndUserText.label : 'Total Release Hold Amount (D)'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'TOTR'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as TotRelHoldAmount,

         @EndUserText.label : 'Total Net Certified Amount (A+B-C+D)'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'TOTN'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as TotNetCertAmount,

         @EndUserText.label : 'Income Tax (TDS)'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'SDIT'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as IncomeTaxTDS,


         @EndUserText.label : 'Amount Payable  (A+B-C+D-E)'
         @Semantics.amount.currencyCode : 'zcurr'
         sum(case
         when a3.itm_code = 'AMTP'
         then cast(a3.thisbill as abap.curr( 15, 2 ))
         else cast('0' as abap.curr( 15, 2 ))
         end )             as AmountPayable,

         @EndUserText.label : 'RTGS Number'
         ''                as RTGSNumber,
         @EndUserText.label : 'RTGS Date'
         ''                as RTGSDate,
         @EndUserText.label : 'RTGS/Cheque Amount'
         ''                as RTGSAmount,
         @EndUserText.label : 'Invoice Document No'
         ''                as InvDocNo,
         @EndUserText.label : 'Retention Doc'
         a4.AccountingDocument                as RetentionDoc,
         @EndUserText.label : 'Recovery Document'
         a6.AccountingDocument                as RecoveryDoc,
         @EndUserText.label : 'Hold Document'
         a6.AccountingDocument               as HoldDoc,
         @EndUserText.label : 'Release Document'
         a6.AccountingDocument               as RelDoc,
         @EndUserText.label : 'Advance document'
         a6.AccountingDocument   as AdvDoc







}
group by
  a1.ra_bill_no,
  a1.ebeln,
  a1.wekrs,
  a1.zplant_name,
  a1.lifnr,
  a1.zsupplier_name,
  a1.pan,
  a1.gstin,
  a2.YY1_OriginalContractNo_PDH,
  a1.billtype,
  a1.appr5,
  a1.vendor_invoice,
  a1.bill_date,
  a1.post_date,
  a1.ra_bill_from,
  a1.ra_bill_to,
  a3.zcurr,
  a4.AccountingDocument,
  a5.AccountingDocument,
  a6.AccountingDocument
