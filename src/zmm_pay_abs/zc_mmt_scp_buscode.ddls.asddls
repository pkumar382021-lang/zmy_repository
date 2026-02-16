@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZMMT_SCP_BUSCODE'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_MMT_SCP_BUSCODE
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_MMT_SCP_BUSCODE
  association [1..1] to ZR_MMT_SCP_BUSCODE as _BaseEntity on $projection.COMPANYCODE = _BaseEntity.COMPANYCODE and $projection.BUSINESSPLACE = _BaseEntity.BUSINESSPLACE
{
  key Companycode,
  key Businessplace,
  Businessplacedesc,
  @Semantics: {
    User.Createdby: true
  }
  Localcreatedby,
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  Localcreatedat,
  @Semantics: {
    User.Localinstancelastchangedby: true
  }
  Locallastchangedby,
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  Locallastchangedat,
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  Lastchangedat,
  _BaseEntity
}
