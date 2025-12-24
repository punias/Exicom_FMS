
@EndUserText.label: 'Freight Management Service'
define service ZUI_FMS_SERVICE {
  expose ZC_TRN_ORDER as FreightOrders;
  expose ZC_TRN_ROUTE as Routes;
  expose ZC_TRN_TRANSPORTER as Transporters;
  expose ZC_TRN_RATE as RateCards;
  expose ZC_TRN_ANALYTICS as FreightAnalytics;
  expose ZC_TRN_ADD_COST_ANNO as AdditionalCostReport;
}
