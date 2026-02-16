@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'rabill lastest'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMM_RABILL_PAYABSTRACT_MAXDAT1 as select from zmmt_scp_pa_h1
{
    key ebeln,
        max( post_date  ) as DateCreated
} group by ebeln
