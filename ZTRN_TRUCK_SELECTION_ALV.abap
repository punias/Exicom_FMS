
REPORT ZTRN_TRUCK_SELECTION_ALV.

TABLES: ztrn_rate_hdr, ztrn_route_hdr.

PARAMETERS: p_route TYPE ztrn_route_id,
            p_truck TYPE ztrn_truck_type_code,
            p_weight TYPE ztrn_weight OPTIONAL,
            p_volume TYPE ztrn_volume OPTIONAL.

TYPES: BEGIN OF ty_data,
         bp_no TYPE bu_partner,
         bp_name TYPE bu_partner_name,
         rate_per_km TYPE ztrn_rate_per_km,
         dist_km TYPE ztrn_distance_km,
         base_cost TYPE ztrn_amount,
         loading_charges TYPE ztrn_amount,
         total_cost TYPE ztrn_amount,
         rating TYPE ztrn_rating,
         fleet_size TYPE ztrn_fleet_size,
         ranking_score TYPE f,
         currency TYPE waers,
       END OF ty_data.

DATA: gt_data TYPE STANDARD TABLE OF ty_data,
      gs_data TYPE ty_data,
      lo_rate_engine TYPE REF TO zcl_trn_rate_engine,
      lo_selection TYPE REF TO zcl_trn_selection,
      lt_rates TYPE zcl_trn_rate_engine=>tt_rate_calculation,
      lt_ranking TYPE zcl_trn_selection=>tt_transporter_ranking.

START-OF-SELECTION.

  CREATE OBJECT lo_rate_engine.
  CREATE OBJECT lo_selection.

  " Calculate rates using rate engine
  lo_rate_engine->calculate_rate(
    EXPORTING
      iv_route_id   = p_route
      iv_truck_type = p_truck
      iv_weight     = p_weight
      iv_volume     = p_volume
    IMPORTING
      et_rates      = lt_rates
  ).

  " Get transporter rankings
  lo_selection->rank_transporters(
    EXPORTING
      iv_route_id   = p_route
      iv_truck_type = p_truck
      iv_weight     = p_weight
      iv_volume     = p_volume
    IMPORTING
      et_ranking    = lt_ranking
  ).

  " Combine data for display
  LOOP AT lt_ranking INTO DATA(ls_ranking).
    READ TABLE lt_rates INTO DATA(ls_rate)
      WITH KEY bp_no = ls_ranking-bp_no.
    
    IF sy-subrc = 0.
      CLEAR gs_data.
      gs_data-bp_no = ls_ranking-bp_no.
      gs_data-rate_per_km = ls_rate-rate_per_km.
      gs_data-dist_km = ls_rate-distance_km.
      gs_data-base_cost = ls_rate-base_cost.
      gs_data-loading_charges = ls_rate-loading_charges.
      gs_data-total_cost = ls_ranking-total_cost.
      gs_data-rating = ls_ranking-rating.
      gs_data-fleet_size = ls_ranking-fleet_size.
      gs_data-ranking_score = ls_ranking-ranking_score.
      gs_data-currency = ls_ranking-currency.
      
      " Get BP name
      SELECT SINGLE businesspartnerfullname
        FROM I_BusinessPartner
        INTO gs_data-bp_name
       WHERE BusinessPartner = ls_ranking-bp_no.
      
      APPEND gs_data TO gt_data.
    ENDIF.
  ENDLOOP.

  " Sort by ranking score (best first)
  SORT gt_data BY ranking_score DESCENDING.

  " Display ALV
  cl_salv_table=>factory(
    IMPORTING r_salv_table = DATA(lo_alv)
    CHANGING  t_table = gt_data
  ).

  " Set column headers
  DATA(lo_columns) = lo_alv->get_columns( ).
  lo_columns->set_optimize( abap_true ).

  DATA(lo_column) = lo_columns->get_column( 'BP_NO' ).
  lo_column->set_short_text( 'Transporter' ).
  lo_column->set_medium_text( 'Business Partner' ).
  lo_column->set_long_text( 'Business Partner Number' ).

  lo_column = lo_columns->get_column( 'RANKING_SCORE' ).
  lo_column->set_short_text( 'Score' ).
  lo_column->set_medium_text( 'Ranking Score' ).
  lo_column->set_long_text( 'Transporter Ranking Score' ).

  lo_alv->display( ).
