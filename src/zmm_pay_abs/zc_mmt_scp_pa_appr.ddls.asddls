@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZMMT_SCP_PA_APPR'
}
@AccessControl.authorizationCheck: #MANDATORY
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  } */
define root view entity ZC_MMT_SCP_PA_APPR
  provider contract transactional_query
  as projection on ZR_MMT_SCP_PA_APPR
  association [1..1] to ZR_MMT_SCP_PA_APPR as _BaseEntity on $projection.Werks = _BaseEntity.Werks and $projection.AppLevel = _BaseEntity.AppLevel
                                                         and    $projection.BillType = _BaseEntity.BillType and $projection.PurchaseGrp = _BaseEntity.PurchaseGrp

{
  key Werks,
  key AppLevel,
@EndUserText.label: 'Bill Type'
  key BillType,
@EndUserText.label: 'Purchase Group'
  key PurchaseGrp,
  @EndUserText.label: 'Amount'
  Amount,
  Username,
  EmailID,
  Department,
  @Semantics: {
    user.createdBy: true
  }
  LocalCreatedBy,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  LocalCreatedAt,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  LocalLastChangedBy,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  LocalLastChangedAt,
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  LastChangedAt,
  _BaseEntity
}
