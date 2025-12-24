@EndUserText.label: 'Route Distance Interface View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity ZI_TRN_ROUTE_DIST
  as select from ztrn_route_dist
{
  key route_id,
      dist_km,
      transit_days,
      route_type,
      toll_charges,
      created_by,
      created_at,
      changed_by,
      changed_at
}

