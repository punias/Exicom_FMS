@EndUserText.label: 'Route Master Interface View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity ZI_TRN_ROUTE
  as select from ztrn_route_hdr as RouteHdr
  association [0..1] to ZI_TRN_ROUTE_DIST as _RouteDist
    on $projection.route_id = _RouteDist.route_id
{
  key route_id,
      route_desc,
      source_loc,
      dest_loc,
      source_loc_desc,
      dest_loc_desc,
      active,
      created_by,
      created_at,
      changed_by,
      changed_at,
      
  _RouteDist
}
where active = 'X'

