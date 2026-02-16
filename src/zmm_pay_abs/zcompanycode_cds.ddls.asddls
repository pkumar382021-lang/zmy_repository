@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Company code table'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZCOMPANYCODE_CDS as select from ztbl_companycode
{
    key companycode as Companycode,
    key businessplace as Businessplace,
        sectioncode as Sectioncode,
    companyname as Companyname,
    address as Address,    
    gstin as Gstin,
    pan as Pan,
    tan as Tan,
    cin as Cin,
    emailid as Emailid,
    website as Website
}
