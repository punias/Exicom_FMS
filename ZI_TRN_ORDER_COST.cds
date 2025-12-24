@EndUserText.label: 'Freight Order Cost Interface View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity ZI_TRN_ORDER_COST
  as select from ztrn_order_cost
{
  key frt_order_no,
  key cost_type,
      amount,
      currency,
      cost_element,
      gl_account,
      created_by,
      created_at,
      changed_by,
      changed_at
}

