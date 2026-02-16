@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'GL Account F4  Payment Abstract'
define root view entity ZMM_RABILL_PAY_ABSTRACT_GL
  as select from I_CnsldtnGLAccountVH as a
{
  key a.GLAccount,
      a.GLAccountName as GLAccountType
}
where a.GLAccount like '00127%'
//  and ( a.BankReconciliationAccount    =  '0000210100'
//  or a.BankReconciliationAccount    =  '0000210000'
//          )
group by
  a.GLAccount,
  a.GLAccountName
