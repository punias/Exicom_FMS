@EndUserText.label: 'Rate Card Consumption View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@Search.searchable: true
define view ZC_TRN_RATE
  as select from ZI_TRN_RATE as Rate
  association [0..*] to ZI_TRN_RATE_ITM as _RateItems
    on $projection.rate_id = _RateItems.rate_id
  association [0..1] to ZC_TRN_TRANSPORTER as _Transporter
    on $projection.bp_no = _Transporter.bp_no
{
  key Rate.rate_id,
      Rate.bp_no,
      Rate.valid_from,
      Rate.valid_to,
      Rate.currency,
      Rate.status,
      Rate.created_by,
      Rate.created_at,
      Rate.changed_by,
      Rate.changed_at,
      
  _RateItems,
  _Transporter
}

