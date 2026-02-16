@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View Line Master'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZC_PA_LINE_MASTER 
provider contract transactional_query
as projection on ZMM_PA_LINE_MASTER

{
    key SrNoN,
    SrNoC,
    ItmCode,
    Description,
    GlCode,
    Shkzg,
    Umskz,
    Deduction,
    Manual,
    Addition,
    CukyField,
    Attachment,
    Mimetype,
    Filename,
    FileStatus,
    TemplateStatus,
    LocalCreatedBy,
    LocalCreatedAt,
    LocalLastChangedBy,
    LocalLastChangedAt,
    LastChangedAt
}
