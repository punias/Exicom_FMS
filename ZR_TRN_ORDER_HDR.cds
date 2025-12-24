@EndUserText.label: 'Freight Order Header RAP'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZR_TRN_ORDER_HDR
  as projection on ZC_TRN_ORDER
{
  key frt_order_no,
      order_date,
      status,
      sd_delivery,
      sd_shipment,
      bp_no,
      route_id,
      truck_type,
      rate_id,
      base_cost,
      additional_cost,
      total_cost,
      currency,
      cost_center,
      profit_center,
      approval_status,
      fi_doc_no,
      fi_fisc_year,
      created_by,
      created_at,
      changed_by,
      changed_at,
      
  /* Associations */
  _OrderItems,
  _OrderCosts,
  _Transporter,
  _Route
}

