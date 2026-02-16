@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZMMT_SCP_TAXMAIN'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_MMT_SCP_TAXMAIN
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_MMT_SCP_TAXMAIN
  association [1..1] to ZR_MMT_SCP_TAXMAIN as _BaseEntity on $projection.TAXCODE = _BaseEntity.TAXCODE and $projection.ITEMCODE = _BaseEntity.ITEMCODE
{
  key TaxCode,
  key ItemCode,
  @Consumption: {
    Valuehelpdefinition: [ {
      Entity.Element: 'Currency', 
      Entity.Name: 'I_CurrencyStdVH', 
      Useforvalidation: true
    } ]
  }
  CukyField,
  @Semantics: {
    Amount.Currencycode: 'CukyField'
  }
  TaxPer,
  Description,
  @Semantics: {
    User.Createdby: true
  }
  LocalCreatedBy,
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  LocalCreatedAt,
  @Semantics: {
    User.Localinstancelastchangedby: true
  }
  LocalLastChangedBy,
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  LocalLastChangedAt,
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  LastChangedAt,
  _BaseEntity
}
