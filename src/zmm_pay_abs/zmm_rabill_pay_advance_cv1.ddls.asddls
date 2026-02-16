@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Advance Data'
define root view entity ZMM_RABILL_PAY_ADVANCE_CV1
  as select from ZMM_RABILL_PAY_ABSTRACT_FINAL2 as a
    inner join   zmmt_scp_pa_mas1               as b on a.SrNo = b.sr_no_n 
{
  key a.RaBillNo,
      a.Ebeln,
      @ObjectModel.sort.enabled: true
      a.SrNo,
      a.SrNumber,
      a.ItemCode,
      a.PaMasterDescription,
      a.Tax,
      a.GlAcc,
      a.zcurr,
      @Semantics.amount.currencyCode: 'zcurr'
      sum(a.UpToDate) as UpToDate,
      @Semantics.amount.currencyCode: 'zcurr'
      sum(a.UpToDate)          as UpToPreviousBill,
      @Semantics.amount.currencyCode: 'zcurr'
      sum(a.ThisBill)               as ThisBill,
      a.Remarks,
      b.umskz                  as Calc,
      case b.manual
              when 'M'
              then 'false'
              when ''
              then 'false'
              else 'false' end as Edit,
              a.tax_code

}
//where
//    a.ItemCode = 'ADMO' or  a.ItemCode = 'ADWD'
//            or  a.ItemCode = 'ADMT' or a.ItemCode = 'ACST'
//           or a.ItemCode = 'ASGT' or a.ItemCode = 'AIGT'
//            or  a.ItemCode = 'SDIT' or a.ItemCode = 'TOTD'
//           or a.ItemCode = 'AMTP' 
group by
  a.RaBillNo,
  a.Ebeln,
  a.SrNo,
  a.SrNumber,
  a.ItemCode,
  a.PaMasterDescription,
  a.Tax,
  a.GlAcc,
  a.zcurr,
//  a.UpToDate,
////  a.UpToPreviousBill,
//  a.ThisBill,
  a.Remarks,
  b.umskz,
  b.manual,
   a.tax_code
