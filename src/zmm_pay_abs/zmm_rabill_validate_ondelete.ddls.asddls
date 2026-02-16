@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval level Display'
define root view entity ZMM_RABILL_VALIDATE_ONDELETE
  as select from    zmmt_scp_pa_aprl       as a
    left outer join I_JournalEntry         as b on a.ra_bill_no = b.AccountingDocumentHeaderText
    left outer join I_SupplierInvoiceAPI01 as c on a.ra_bill_no = c.DocumentHeaderText

{

  key a.ra_bill_no         as RaBillNo,
      a.app_level          as Levell,
      a.appr_status        as Status,
      a.email_id           as UserName,
      a.user_name          as UserID,
      a.department         as Department,
      a.remark             as Remark,
      b.AccountingDocument as AccountingDocument,
      b.ReverseDocument    as ReversedDocumentAccounts,
      b.IsReversal,
      b.IsReversed,
      c.SupplierInvoice    as SupplierInvoice,
      c.ReverseDocument    as ReversedDocumentSupplier

}

group by
  a.ra_bill_no,
  a.app_level,
  a.appr_status,
  a.remark,
  a.department,
  a.user_name,
  a.email_id,
  b.AccountingDocument,
  b.ReverseDocument,
  c.SupplierInvoice,
  c.ReverseDocument,
  b.IsReversal,
  b.IsReversed
