@EndUserText.label: 'Truck Type Interface View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity ZI_TRN_TRUCK_TYPE
  as select from ztrn_truck_type
{
  key truck_type,
      truck_type_desc,
      capacity_ton,
      capacity_cbm,
      active,
      created_by,
      created_at,
      changed_by,
      changed_at
}
where active = 'X'

