
@UI.headerInfo: {
  typeName: 'Freight Order',
  typeNamePlural: 'Freight Orders',
  title: { value: 'order_no' },
  description: { value: 'bp_no' }
}
annotate view ZC_TRN_ADD_COST_ANNO with {
  @UI.lineItem: [ { 
    position: 10,
    importance: #HIGH,
    label: 'Order Number'
  } ]
  order_no;
  
  @UI.lineItem: [ { 
    position: 20,
    importance: #HIGH,
    label: 'Business Partner'
  } ]
  bp_no;
  
  @UI.lineItem: [ { 
    position: 30,
    importance: #HIGH,
    label: 'Base Cost'
  } ]
  base_cost;
  
  @UI.lineItem: [ { 
    position: 40,
    importance: #HIGH,
    label: 'Total Cost'
  } ]
  total_cost;
  
  @UI.lineItem: [ { 
    position: 50,
    importance: #HIGH,
    label: 'Additional Cost'
  } ]
  additional_cost;
  
  @UI.lineItem: [ { 
    position: 60,
    importance: #MEDIUM,
    label: 'Order Date'
  } ]
  order_date;
  
  @UI.facet: [ {
    id: 'idIdentification',
    type: #IDENTIFICATION_REFERENCE,
    label: 'Order Details',
    position: 10
  } ]
  order_no;
  
  @UI.facet: [ {
    id: 'idTransporter',
    type: #REFERENCE,
    label: 'Transporter',
    targetQualifier: '_Transporter',
    position: 20
  } ]
  bp_no;
};
