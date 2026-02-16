@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Fetch Business Section Code'
define root view entity ZMM_RABILL_PAY_ABSTRACT_BP
  as select from zmmt_scp_buscode as a
  left outer join ztbl_companycode as b on a.companycode = b.companycode and a.businessplace = b.businessplace               
{
  key a.companycode       as CompanyCode,
  key a.businessplace     as BusinessPlace,
//  key a.businessplace     as SectionCode,
  key b.sectioncode     as SectionCode,
      a.businessplacedesc as Descr
//} group by companycode , businessplace , businessplacedesc
} group by a.companycode , a.businessplace , a.businessplacedesc,b.sectioncode
