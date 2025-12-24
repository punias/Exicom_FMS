@EndUserText.label: 'Freight Order Items Consumption View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view ZC_TRN_ORDER_ITM
  as select from ZI_TRN_ORDER_ITM
{
  key frt_order_no,
  key item_no,
      material,
      material_desc,
      qty,
      unit,
      weight,
      weight_unit,
      volume,
      volume_unit,
      created_by,
      created_at,
      changed_by,
      changed_at
}

