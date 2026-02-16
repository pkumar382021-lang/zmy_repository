@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Profir center F4'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_PAYABS_PRCTR
  as select from I_PrftCtrCompanyCodeAssignment as a
  left outer join I_ProfitCenterText as b on b.ProfitCenter = a.ProfitCenter

{

  key a.ProfitCenter,
  key a.CompanyCode as CompCode,
  b.ProfitCenterName
  
//      ProfitCenterName,
      
//      substring(ProfitCenter,1,4) as CompCode
      
}
