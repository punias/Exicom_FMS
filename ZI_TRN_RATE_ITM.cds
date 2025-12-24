@EndUserText.label: 'Rate Card Items Interface View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity ZI_TRN_RATE_ITM
  as select from ztrn_rate_itm as RateItm
  association [0..1] to ZI_TRN_ROUTE as _Route
    on $projection.route_id = _Route.route_id
  association [0..1] to ZI_TRN_TRUCK_TYPE as _TruckType
    on $projection.truck_type = _TruckType.truck_type
{
  key rate_id,
  key item_no,
      route_id,
      truck_type,
      rate_per_km,
      loading_charges,
      unloading_charges,
      min_charge,
      created_by,
      created_at,
      changed_by,
      changed_at,
      
  _Route,
  _TruckType
}

