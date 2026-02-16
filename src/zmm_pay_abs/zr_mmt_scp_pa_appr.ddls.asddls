@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZMMT_SCP_PA_APPR'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_MMT_SCP_PA_APPR
  as select from zmmt_scp_pa_appr
{
  key werks as Werks,
  key app_level as AppLevel,
  @EndUserText.label : 'Type of Bill'
  key billtype as   BillType,
  @EndUserText.label : 'Purchasing Group'
  key purchasegrp as PurchaseGrp,
  @EndUserText.label : 'Amount'
  amount    as  Amount ,
  username as Username,
  email_id as EmailID,
  department as Department,
  @Semantics.user.createdBy: true
  local_created_by as LocalCreatedBy,
  @Semantics.systemDateTime.createdAt: true
  local_created_at as LocalCreatedAt,
  @Semantics.user.localInstanceLastChangedBy: true
  local_last_changed_by as LocalLastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  local_last_changed_at as LocalLastChangedAt,
  @Semantics.systemDateTime.lastChangedAt: true
  last_changed_at as LastChangedAt
}
