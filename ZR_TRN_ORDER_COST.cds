@EndUserText.label: 'Freight Order Cost RAP'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity ZR_TRN_ORDER_COST
  as projection on ZC_TRN_ORDER_COST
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

