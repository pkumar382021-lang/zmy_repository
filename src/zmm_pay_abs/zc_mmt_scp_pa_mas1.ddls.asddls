@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZMMT_SCP_PA_MAS1'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_MMT_SCP_PA_MAS1
  provider contract transactional_query
  as projection on ZR_MMT_SCP_PA_MAS1
  association [1..1] to ZR_MMT_SCP_PA_MAS1 as _BaseEntity on $projection.SrNoN = _BaseEntity.SrNoN
{
  key SrNoN,
  SrNoC,
  ItmCode,
  Description,
  GlCode,
  special_gl_ind,
  Shkzg,
  Umskz,
  Deduction,
  Manual,
  Addition,
  @Consumption: {
    valueHelpDefinition: [ {
      entity.element: 'Currency', 
      entity.name: 'I_CurrencyStdVH', 
      useForValidation: true
    } ]
  }
  CukyField,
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
