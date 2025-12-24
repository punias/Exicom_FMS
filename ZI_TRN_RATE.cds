@EndUserText.label: 'Rate Card Interface View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity ZI_TRN_RATE
  as select from ztrn_rate_hdr as RateHdr
  association [0..*] to ZI_TRN_RATE_ITM as _RateItems
    on $projection.rate_id = _RateItems.rate_id
  association [0..1] to ZI_TRN_TRANSPORTER as _Transporter
    on $projection.bp_no = _Transporter.bp_no
{
  key rate_id,
      bp_no,
      valid_from,
      valid_to,
      currency,
      status,
      created_by,
      created_at,
      changed_by,
      changed_at,
      
  _RateItems,
  _Transporter
}
where status = 'A'

