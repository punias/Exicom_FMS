CLASS zcl_trn_selection DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_transporter_ranking,
             bp_no          TYPE bu_partner,
             rate_id        TYPE ztrn_rate_id,
             total_cost     TYPE ztrn_amount,
             rating         TYPE ztrn_rating,
             fleet_size     TYPE ztrn_fleet_size,
             availability   TYPE abap_boolean,
             ranking_score  TYPE f,
             currency       TYPE waers,
           END OF ty_transporter_ranking.

    TYPES: tt_transporter_ranking TYPE TABLE OF ty_transporter_ranking.

    METHODS: rank_transporters
      IMPORTING
        iv_route_id    TYPE ztrn_route_id
        iv_truck_type  TYPE ztrn_truck_type_code
        iv_weight      TYPE ztrn_weight OPTIONAL
        iv_volume      TYPE ztrn_volume OPTIONAL
      EXPORTING
        et_ranking     TYPE tt_transporter_ranking
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

    METHODS: select_best_transporter
      IMPORTING
        iv_route_id    TYPE ztrn_route_id
        iv_truck_type  TYPE ztrn_truck_type_code
        iv_criteria    TYPE char1 DEFAULT 'C' " C=Cost, R=Rating, A=Availability
      EXPORTING
        ev_bp_no       TYPE bu_partner
        ev_rate_id     TYPE ztrn_rate_id
        ev_total_cost  TYPE ztrn_amount
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS: calculate_ranking_score
      IMPORTING
        iv_cost        TYPE ztrn_amount
        iv_rating      TYPE ztrn_rating
        iv_availability TYPE abap_boolean
        iv_fleet_size  TYPE ztrn_fleet_size
      RETURNING
        VALUE(rv_score) TYPE f.

    METHODS: check_availability
      IMPORTING
        iv_bp_no       TYPE bu_partner
        iv_truck_type  TYPE ztrn_truck_type_code
      RETURNING
        VALUE(rv_available) TYPE abap_boolean.

ENDCLASS.

CLASS zcl_trn_selection IMPLEMENTATION.

  METHOD rank_transporters.
    DATA: lo_rate_engine TYPE REF TO zcl_trn_rate_engine,
          lt_rates       TYPE zcl_trn_rate_engine=>tt_rate_calculation,
          ls_ranking     TYPE ty_transporter_ranking,
          lv_score       TYPE f.

    CLEAR: et_ranking, rv_success.

    " Get rate calculations
    CREATE OBJECT lo_rate_engine.
    lo_rate_engine->calculate_rate(
      EXPORTING
        iv_route_id   = iv_route_id
        iv_truck_type = iv_truck_type
        iv_weight     = iv_weight
        iv_volume     = iv_volume
      IMPORTING
        et_rates      = lt_rates
    ).

    IF lt_rates IS INITIAL.
      RETURN.
    ENDIF.

    " Get transporter details and calculate ranking
    LOOP AT lt_rates INTO DATA(ls_rate).
      CLEAR ls_ranking.

      " Get transporter details
      SELECT SINGLE rating, fleet_size
        FROM ztrn_transporter
        INTO (ls_ranking-rating, ls_ranking-fleet_size)
       WHERE bp_no = ls_rate-bp_no
         AND active = 'X'.

      " Check availability
      ls_ranking-availability = check_availability(
        iv_bp_no      = ls_rate-bp_no
        iv_truck_type = iv_truck_type
      ).

      " Calculate ranking score
      ls_ranking-bp_no = ls_rate-bp_no.
      ls_ranking-rate_id = ls_rate-rate_id.
      ls_ranking-total_cost = ls_rate-total_cost.
      ls_ranking-currency = ls_rate-currency.

      ls_ranking-ranking_score = calculate_ranking_score(
        iv_cost        = ls_rate-total_cost
        iv_rating      = ls_ranking-rating
        iv_availability = ls_ranking-availability
        iv_fleet_size  = ls_ranking-fleet_size
      ).

      APPEND ls_ranking TO et_ranking.
    ENDLOOP.

    " Sort by ranking score (descending)
    SORT et_ranking BY ranking_score DESCENDING.

    rv_success = abap_true.

  ENDMETHOD.

  METHOD select_best_transporter.
    DATA: lt_ranking TYPE tt_transporter_ranking,
          ls_ranking TYPE ty_transporter_ranking.

    CLEAR: ev_bp_no, ev_rate_id, ev_total_cost, rv_success.

    " Get transporter rankings
    rank_transporters(
      EXPORTING
        iv_route_id   = iv_route_id
        iv_truck_type = iv_truck_type
      IMPORTING
        et_ranking    = lt_ranking
    ).

    IF lt_ranking IS INITIAL.
      RETURN.
    ENDIF.

    " Select based on criteria
    CASE iv_criteria.
      WHEN 'C'. " Cost - lowest cost
        SORT lt_ranking BY total_cost ASCENDING.
      WHEN 'R'. " Rating - highest rating
        SORT lt_ranking BY rating DESCENDING.
      WHEN 'A'. " Availability - available first
        SORT lt_ranking BY availability DESCENDING ranking_score DESCENDING.
      WHEN OTHERS.
        " Default: Use ranking score
        SORT lt_ranking BY ranking_score DESCENDING.
    ENDCASE.

    " Get best transporter
    READ TABLE lt_ranking INTO ls_ranking INDEX 1.
    IF sy-subrc = 0.
      ev_bp_no = ls_ranking-bp_no.
      ev_rate_id = ls_ranking-rate_id.
      ev_total_cost = ls_ranking-total_cost.
      rv_success = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD calculate_ranking_score.
    DATA: lv_cost_score TYPE f,
          lv_rating_score TYPE f,
          lv_availability_score TYPE f,
          lv_fleet_score TYPE f.

    " Normalize cost (lower is better) - assume max cost 100000
    lv_cost_score = 1 - ( iv_cost / 100000 ).
    IF lv_cost_score < 0.
      lv_cost_score = 0.
    ENDIF.

    " Rating score (0-5 scale, higher is better)
    lv_rating_score = iv_rating / 5.

    " Availability score
    lv_availability_score = COND #( WHEN iv_availability = abap_true THEN 1 ELSE 0 ).

    " Fleet size score (normalize, assume max 100)
    lv_fleet_score = iv_fleet_size / 100.
    IF lv_fleet_score > 1.
      lv_fleet_score = 1.
    ENDIF.

    " Weighted average: Cost 40%, Rating 30%, Availability 20%, Fleet 10%
    rv_score = ( lv_cost_score * 0.4 ) +
               ( lv_rating_score * 0.3 ) +
               ( lv_availability_score * 0.2 ) +
               ( lv_fleet_score * 0.1 ).

  ENDMETHOD.

  METHOD check_availability.
    " Simplified availability check
    " In real implementation, check against active orders, fleet capacity, etc.
    DATA: lv_active_orders TYPE i.

    SELECT COUNT(*)
      FROM ztrn_order_hdr
      INTO lv_active_orders
     WHERE bp_no = iv_bp_no
       AND status IN ('I', 'P') " In Progress, Pending
       AND truck_type = iv_truck_type.

    " Assume transporter is available if active orders < fleet_size
    SELECT SINGLE fleet_size
      FROM ztrn_transporter
      INTO @DATA(lv_fleet_size)
     WHERE bp_no = @iv_bp_no
       AND active = 'X'.

    IF lv_fleet_size > lv_active_orders.
      rv_available = abap_true.
    ELSE.
      rv_available = abap_false.
    ENDIF.

  ENDMETHOD.

ENDCLASS.

