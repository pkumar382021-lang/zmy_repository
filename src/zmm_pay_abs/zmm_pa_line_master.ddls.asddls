@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payment Abstract Line Master'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.semanticKey: ['SrNoN']
define root view entity ZMM_PA_LINE_MASTER
  as select from zmmt_pa_linemstr
{
  key sr_no_n               as SrNoN,
      sr_no_c               as SrNoC,
      itm_code              as ItmCode,
      description           as Description,
      gl_code               as GlCode,
      shkzg                 as Shkzg,
      umskz                 as Umskz,
      deduction             as Deduction,
      manual                as Manual,
      addition              as Addition,
      cuky_field            as CukyField,
      attachment            as Attachment,
      mimetype              as Mimetype,
      filename              as Filename,
      file_status           as FileStatus,
      template_status       as TemplateStatus,
      local_created_by      as LocalCreatedBy,
      local_created_at      as LocalCreatedAt,
      local_last_changed_by as LocalLastChangedBy,
      local_last_changed_at as LocalLastChangedAt,
      last_changed_at       as LastChangedAt
}
