@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Validation for advacne request'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_ADV_REQ_VALI
as select from I_AccountingDocumentJournal( P_Language : $session.system_language ) as A1

{
key A1.AccountingDocumentHeaderText as ra_bill_no
}
where A1.AccountingDocumentType = 'KZ'
      and A1.ReversalReferenceDocument = ''
      
      group by
      A1.AccountingDocumentHeaderText
      
//as select from I_AccountingDocumentJournal( P_Language : $session.system_language ) as A1 
//inner join zmmt_scp_rab_ad1 as A2 on A1.AccountingDocumentHeaderText = A2.ra_bill_no and A1.AccountingDocumentType = 'KZ'
//                                                                                     and A1.ReversalReferenceDocument = ''
//{
//    key A1.AccountingDocumentHeaderText as ra_bill_no,
//    
//    case A2.adv_type
//    when 'ADMO'
//    then cast(sum(A2.tot_req_amt) as abap.dec( 23, 2 ))
//    else 0.00
//    end as tot_adv_mob_adv,
//    
//    case A2.adv_type
//    when 'ADMT'
//    then cast(sum(A2.tot_req_amt) as abap.dec( 23, 2 ))
//    else 0.00
//    end as tot_adv_mat_adv,
//    
//    case A2.adv_type
//    when 'ADWD'
//    then cast(sum(A2.tot_req_amt) as abap.dec( 23, 2 ))
//    else 0.00
//    end as tot_adv_adoc_adv
//}
//group by
//A1.AccountingDocumentHeaderText,
//A2.adv_type
