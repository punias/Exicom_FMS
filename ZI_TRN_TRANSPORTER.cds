@EndUserText.label: 'Transporter Interface View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity ZI_TRN_TRANSPORTER
  as select from ztrn_transporter as Transporter
  association [0..1] to I_BusinessPartner as _BusinessPartner
    on $projection.bp_no = _BusinessPartner.BusinessPartner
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
      changed_at,
      
  _BusinessPartner
}
where active = 'X'

