@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consume Root View Rabill Pay Abstract'
@Metadata.allowExtensions: true
define root view entity ZMM_RABILL_PAY_ABSTRACT_HEAD1
  as select distinct from ZMM_RABILL_PAY_ABSTRACT_HEADER as a
    left outer join       zmmt_scp_tnc1                  as b on a.Ebeln = b.ebeln
    left outer join       zmmt_scp_rab_rec               as c on a.Rabillno = c.ra_bill_no
    left outer join       ZMM_RABILL_PAY_ABSTRACT_ADVDT  as d on a.Rabillno = d.ra_bill_no
    left outer join       I_PurchaseOrderAPI01           as e on a.Ebeln = e.PurchaseOrder
    left outer join       I_ServiceEntrySheetAPI01       as f on  a.Ebeln          = f.PurchaseOrder
                                                              and a.Rabillno       = f.ServiceEntrySheetName
                                                              and f.ApprovalStatus = '30'
                                                              and f.IsDeleted = ''

    left outer join       zmmt_scp_rab_ad1               as g on a.Rabillno = g.ra_bill_no

{
  key a.Rabillno,
  key a.Ebeln,
      case
      when a.Rabillno like '_/%'
        or a.Rabillno like '__/%'
      then g.advtype_desc
      else 'RA Bill'
      end                                                      as ra_bill_type,

      a.inv_num,
      a.inv_date,
      a.CompanyCode,
      a.CompanyCodeName,

      case
      when d.work_from is not null
      then d.work_from
      else a.Rabillfrom
      end                                                      as Rabillfrom,

      case
      when d.work_to is not null
      then d.work_to
      else a.Rabillto
      end                                                      as Rabillto,

      a.Supplier,
      a.SupplierName,
      a.Plant,
      a.PlantName,
      a.Country,
      a.Region,
      a.State1                                                 as State,
      a.Gstin,
      a.PAN,
      a.GlAccNo,
      a.VendorInvoice,
      a.HouseBankId,
      a.AccountId,
      a.BillDate,
      a.PostingDate,
      a.ItemCode,
      a.zcurr,
      a.thisbill,
      a.uptodate,
      a.uptolast,
      a.remarks,
      a.SrNo,
      a.SrNumber,
      a.PaMasterDescription,
      a.GlAcc,
      a.Tax,
      a.BusinessPlace,
      a.Sectioncode,
      a.InvDate,
      a.InvNum,
      b.zwo_desc                                               as WoDesc,
      //      c.inv_date,
      //      c.inv_no,
      a.ProfitCenter,
      ''                                                       as Flag,
      b.znarration                                             as narration,
      cast( e.PurgReleaseTimeTotalAmount as abap.dec( 14, 2 )) as woamt,
      f.ServiceEntrySheet,
      e.YY1_SecurityRetension1_PDH,
      e.YY1_BGApplicability_PDH,
      cast( ' ' as abap.char( 2 ))                             as tds_type,
      cast( ' ' as abap.char( 2 ))                             as tds_code,
      cast( '0.00' as abap.dec( 5, 2 ))                        as tds_percent



}
group by
  a.Rabillno,
  a.Ebeln,
  a.Rabillfrom,
  a.Rabillto,
  a.Supplier,
  a.SupplierName,
  a.Plant,
  a.PlantName,
  a.Country,
  a.Region,
  a.State1,
  a.Gstin,
  a.PAN,
  a.GlAccNo,
  a.VendorInvoice,
  a.HouseBankId,
  a.AccountId,
  a.BillDate,
  a.PostingDate,
  a.ItemCode,
  a.zcurr,
  a.thisbill,
  a.uptodate,
  a.uptolast,
  a.remarks,
  a.SrNo,
  a.SrNumber,
  a.PaMasterDescription,
  a.GlAcc,
  a.Tax,
  a.BusinessPlace,
  a.Sectioncode,
  a.InvDate,
  a.InvNum,
  b.zwo_desc,
  //  c.inv_date,
  //  c.inv_no,
  d.work_from,
  d.work_to,
  a.ProfitCenter,
  b.znarration,
  e.PurgReleaseTimeTotalAmount,
  f.ServiceEntrySheet,
  a.inv_num,
  a.inv_date,
  a.CompanyCode,
  a.CompanyCodeName,
  e.YY1_SecurityRetension1_PDH,
  e.YY1_BGApplicability_PDH,
  g.advtype_desc
