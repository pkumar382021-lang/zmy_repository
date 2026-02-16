@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'F4 help for WO number'
//@Metadata.ignorePropagatedAnnotations: true
define root view entity zmm_f4_ebeln as select from    I_PurchaseOrderAPI01 as a
    left outer join I_Supplier           as b on a.Supplier = b.Supplier
    left outer join I_PurchaseOrderItemAPI01 as c on a.PurchaseOrder = c.PurchaseOrder
{
  key a.PurchaseOrder,
      b.SupplierName as PurchaseOrderType,
      a.PurchaseOrderDate,
      a.CompanyCode,
      c.Plant
}
where
     a.PurchaseOrderType = 'ZPO2' or a.PurchaseOrderType = 'ZPO4' 
     or a.PurchaseOrderType = 'ZPO6' 
     
group by
a.PurchaseOrder,
      b.SupplierName,
      a.PurchaseOrderDate,
      a.CompanyCode,
      c.Plant
     


