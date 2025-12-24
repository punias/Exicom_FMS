@EndUserText.label: 'Freight Order Interface View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity ZI_TRN_ORDER
  as select from ztrn_order_hdr as OrderHdr
  association [0..*] to ZI_TRN_ORDER_ITM as _OrderItems
    on $projection.frt_order_no = _OrderItems.frt_order_no
  association [0..*] to ZI_TRN_ORDER_COST as _OrderCosts
    on $projection.frt_order_no = _OrderCosts.frt_order_no
  association [0..1] to ZI_TRN_TRANSPORTER as _Transporter
    on $projection.bp_no = _Transporter.bp_no
  association [0..1] to ZI_TRN_ROUTE as _Route
    on $projection.route_id = _Route.route_id
  association [0..1] to ZI_TRN_RATE as _Rate
    on $projection.rate_id = _Rate.rate_id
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
      
  _OrderItems,
  _OrderCosts,
  _Transporter,
  _Route,
  _Rate
}

