
@AbapCatalog.sqlViewName: 'ZVTRNADD'
@EndUserText.label: 'Additional Cost Report'
@Analytics.dataCategory: #CUBE
@Analytics.query: true
@AccessControl.authorizationCheck: #CHECK
define view ZC_TRN_ADD_COST_ANNO
  as select from ZI_TRN_ORDER as Order
  association [0..1] to ZI_TRN_TRANSPORTER as _Transporter
    on Order.bp_no = _Transporter.bp_no
{
  key Order.frt_order_no as order_no,
      Order.bp_no,
      Order.base_cost,
      Order.total_cost,
      ( Order.total_cost - Order.base_cost ) as additional_cost,
      Order.order_date,
      Order.status,
      Order.currency,
      
  _Transporter
}
