@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Rabill Approval Display'
define root view entity ZMM_RABILL_PAY_APPR_DSP_Val
  as select from zmmt_scp_pa_aprl           as a
    inner join   ZMM_RABILL_PAYABST_DISPLAY as b on  a.ra_bill_no  = b.Rabillno
                                                 and a.appr_status = 'INPROCESS'
                                                 and a.user_name   = $session.user
    inner join   ZMM_SCP_RABILL_I           as c on a.ra_bill_no = c.RaBillNo
    inner join   zmmt_scp_ra_payi           as d on  a.ra_bill_no = d.ra_bill_no
                                                 and d.itm_code   = 'AMTP'
{
  key a.ra_bill_no    as RaBillNo,
      c.Ebeln         as Ebeln,
      c.ZplantName    as ZplantName,
      c.ZsupplierName as ZsupplierName,
      c.Pan           as Pan,
      c.Gstin         as Gstin,
      b.InvNo,
      b.InvDate,
      c.CompanyCode,
      c.CompanyCodeName,
      b.ra_bill_type,
      d.zcurr,
      @Semantics.amount.currencyCode : 'zcurr'
      d.thisbill
}
group by
  a.ra_bill_no,
  c.Ebeln,
  c.ZplantName,
  c.ZsupplierName,
  c.Pan,
  c.Gstin,
  b.InvNo,
  b.InvDate,
  c.CompanyCode,
  c.CompanyCodeName,
  b.ra_bill_type,
  d.thisbill,
  d.zcurr
