@EndUserText.label: 'Freight Order Consumption View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@Search.searchable: true
define view ZC_TRN_ORDER
  as select from ZI_TRN_ORDER as Order
  association [0..*] to ZC_TRN_ORDER_ITM as _OrderItems
    on $projection.frt_order_no = _OrderItems.frt_order_no
  association [0..*] to ZC_TRN_ORDER_COST as _OrderCosts
    on $projection.frt_order_no = _OrderCosts.frt_order_no
  association [0..1] to ZC_TRN_TRANSPORTER as _Transporter
    on $projection.bp_no = _Transporter.bp_no
  association [0..1] to ZC_TRN_ROUTE as _Route
    on $projection.route_id = _Route.route_id
{
  key Order.frt_order_no,
      Order.order_date,
      Order.status,
      Order.sd_delivery,
      Order.sd_shipment,
      Order.bp_no,
      Order.route_id,
      Order.truck_type,
      Order.rate_id,
      Order.base_cost,
      Order.additional_cost,
      Order.total_cost,
      Order.currency,
      Order.cost_center,
      Order.profit_center,
      Order.approval_status,
      Order.fi_doc_no,
      Order.fi_fisc_year,
      Order.created_by,
      Order.created_at,
      Order.changed_by,
      Order.changed_at,
      
  _OrderItems,
  _OrderCosts,
  _Transporter,
  _Route
}

