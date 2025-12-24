@EndUserText.label: 'Freight Order Cost Consumption View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view ZC_TRN_ORDER_COST
  as select from ZI_TRN_ORDER_COST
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

