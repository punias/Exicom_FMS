@EndUserText.label: 'Transporter Consumption View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@Search.searchable: true
define view ZC_TRN_TRANSPORTER
  as select from ZI_TRN_TRANSPORTER
{
  key bp_no,
      gst_no,
      pan_no,
      fleet_size,
      rating,
      active,
      contact_person,
      contact_phone,
      contact_email,
      created_by,
      created_at,
      changed_by,
      changed_at
}

