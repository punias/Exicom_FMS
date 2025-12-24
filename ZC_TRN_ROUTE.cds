@EndUserText.label: 'Route Consumption View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@Search.searchable: true
define view ZC_TRN_ROUTE
  as select from ZI_TRN_ROUTE as Route
  association [0..1] to ZI_TRN_ROUTE_DIST as _RouteDist
    on $projection.route_id = _RouteDist.route_id
{
  key Route.route_id,
      Route.route_desc,
      Route.source_loc,
      Route.dest_loc,
      Route.source_loc_desc,
      Route.dest_loc_desc,
      Route.active,
      _RouteDist.dist_km,
      _RouteDist.transit_days,
      Route.created_by,
      Route.created_at,
      Route.changed_by,
      Route.changed_at,
      
  _RouteDist
}

