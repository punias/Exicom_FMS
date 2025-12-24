@EndUserText.label: 'Freight Analytics Cube'
@Analytics.dataCategory: #CUBE
@Analytics.query: true
@AccessControl.authorizationCheck: #CHECK
define view ZC_TRN_ANALYTICS
  as select from ZI_TRN_ORDER as Order
  association [0..1] to ZI_TRN_TRANSPORTER as _Transporter
    on Order.bp_no = _Transporter.bp_no
  association [0..1] to ZI_TRN_ROUTE as _Route
    on Order.route_id = _Route.route_id
  association [0..1] to ZI_TRN_ROUTE_DIST as _RouteDist
    on Order.route_id = _RouteDist.route_id
{
  @AnalyticsDetails.query.axis: #ROWS
  key Order.frt_order_no,
  
  @AnalyticsDetails.query.axis: #COLUMNS
  Order.order_date,
  
  Order.bp_no,
  Order.route_id,
  Order.status,
  Order.currency,
  
  @Aggregation.default: #SUM
  Order.base_cost as base_cost,
  
  @Aggregation.default: #SUM
  Order.additional_cost as additional_cost,
  
  @Aggregation.default: #SUM
  Order.total_cost as total_cost,
  
  @Aggregation.default: #AVG
  case when _RouteDist.dist_km > 0
    then Order.total_cost / _RouteDist.dist_km
    else 0
  end as cost_per_km,
  
  @Aggregation.default: #SUM
  _RouteDist.dist_km as distance_km,
  
  @Aggregation.default: #COUNT
  @AnalyticsDetails.query.axis: #FREE
  1 as order_count,
  
  _Transporter,
  _Route,
  _RouteDist
}

