@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Error Log for Payment approval'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_PAY_ABS_ERROR as select from zmm_pay_abs_log

{
    key sr_no as SrNo,
    error_type as ErrorType,
    error_desc as ErrorDesc
}
