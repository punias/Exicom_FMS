CLASS zcl_trn_rate_engine DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_rate_calculation,
             rate_id        TYPE ztrn_rate_id,
             bp_no          TYPE bu_partner,
             rate_per_km    TYPE ztrn_rate_per_km,
             loading_charges TYPE ztrn_amount,
             unloading_charges TYPE ztrn_amount,
             min_charge      TYPE ztrn_amount,
             distance_km     TYPE ztrn_distance_km,
             base_cost       TYPE ztrn_amount,
             total_cost      TYPE ztrn_amount,
             currency        TYPE waers,
             rating          TYPE ztrn_rating,
           END OF ty_rate_calculation.

    TYPES: tt_rate_calculation TYPE TABLE OF ty_rate_calculation.

    METHODS: calculate_rate
      IMPORTING
        iv_route_id    TYPE ztrn_route_id
        iv_truck_type  TYPE ztrn_truck_type_code
        iv_weight      TYPE ztrn_weight OPTIONAL
        iv_volume      TYPE ztrn_volume OPTIONAL
      EXPORTING
        et_rates       TYPE tt_rate_calculation
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

    METHODS: calculate_order_cost
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
      EXPORTING
        ev_base_cost    TYPE ztrn_amount
        ev_total_cost   TYPE ztrn_amount
        ev_additional_cost TYPE ztrn_amount
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS: get_valid_rates
      IMPORTING
        iv_route_id    TYPE ztrn_route_id
        iv_truck_type  TYPE ztrn_truck_type_code
        iv_date        TYPE dats DEFAULT sy-datum
      EXPORTING
        et_rates       TYPE tt_rate_calculation.

    METHODS: calculate_distance_cost
      IMPORTING
        iv_rate_per_km TYPE ztrn_rate_per_km
        iv_distance    TYPE ztrn_distance_km
      RETURNING
        VALUE(rv_cost) TYPE ztrn_amount.

ENDCLASS.

CLASS zcl_trn_rate_engine IMPLEMENTATION.

  METHOD calculate_rate.
    DATA: lt_rates TYPE tt_rate_calculation,
          ls_rate  TYPE ty_rate_calculation,
          lv_distance TYPE ztrn_distance_km,
          lv_base_cost TYPE ztrn_amount.

    CLEAR: et_rates, rv_success.

    " Get valid rates for route and truck type
    get_valid_rates(
      EXPORTING
        iv_route_id   = iv_route_id
        iv_truck_type = iv_truck_type
      IMPORTING
        et_rates      = lt_rates
    ).

    " Get distance for route
    SELECT SINGLE dist_km
      FROM ztrn_route_dist
      INTO lv_distance
     WHERE route_id = iv_route_id.

    IF lv_distance IS INITIAL.
      RETURN.
    ENDIF.

    " Calculate costs for each rate
    LOOP AT lt_rates INTO ls_rate.
      " Calculate base cost (rate per km * distance)
      ls_rate-base_cost = calculate_distance_cost(
        iv_rate_per_km = ls_rate-rate_per_km
        iv_distance    = lv_distance
      ).

      " Add loading and unloading charges
      ls_rate-total_cost = ls_rate-base_cost +
                           ls_rate-loading_charges +
                           ls_rate-unloading_charges.

      " Apply minimum charge if applicable
      IF ls_rate-min_charge > 0 AND
         ls_rate-total_cost < ls_rate-min_charge.
        ls_rate-total_cost = ls_rate-min_charge.
      ENDIF.

      " Add weight/volume based charges if provided
      " (Additional logic can be added here)

      ls_rate-distance_km = lv_distance.
      MODIFY lt_rates FROM ls_rate.
    ENDLOOP.

    " Sort by total cost
    SORT lt_rates BY total_cost.

    et_rates = lt_rates.
    rv_success = abap_true.

  ENDMETHOD.

  METHOD calculate_order_cost.
    DATA: ls_order_hdr TYPE ztrn_order_hdr,
          lt_order_itm TYPE TABLE OF ztrn_order_itm,
          ls_rate      TYPE ty_rate_calculation,
          lv_distance  TYPE ztrn_distance_km,
          lv_base_cost TYPE ztrn_amount,
          lv_total_cost TYPE ztrn_amount.

    CLEAR: ev_base_cost, ev_total_cost, ev_additional_cost, rv_success.

    " Get order header
    SELECT SINGLE *
      FROM ztrn_order_hdr
      INTO ls_order_hdr
     WHERE frt_order_no = iv_frt_order_no.

    IF ls_order_hdr IS INITIAL.
      RETURN.
    ENDIF.

    " Get order items
    SELECT *
      FROM ztrn_order_itm
      INTO TABLE lt_order_itm
     WHERE frt_order_no = iv_frt_order_no.

    " Calculate rate
    calculate_rate(
      EXPORTING
        iv_route_id   = ls_order_hdr-route_id
        iv_truck_type = ls_order_hdr-truck_type
      IMPORTING
        et_rates      = DATA(lt_rates)
    ).

    IF lt_rates IS NOT INITIAL.
      READ TABLE lt_rates INTO ls_rate INDEX 1.
      ev_base_cost = ls_rate-base_cost.
      ev_total_cost = ls_rate-total_cost.
      ev_additional_cost = ev_total_cost - ev_base_cost.

      " Update order header
      UPDATE ztrn_order_hdr
         SET base_cost       = ev_base_cost
             total_cost      = ev_total_cost
             additional_cost = ev_additional_cost
             changed_by      = sy-uname
             changed_at      = cl_abap_context_info=>get_system_time( )
       WHERE frt_order_no = iv_frt_order_no.
    ENDIF.

    rv_success = abap_true.

  ENDMETHOD.

  METHOD get_valid_rates.
    DATA: lv_date TYPE dats.

    CLEAR et_rates.

    lv_date = COND #( WHEN iv_date IS INITIAL THEN sy-datum ELSE iv_date ).

    " Get valid rate cards
    SELECT rh~rate_id, rh~bp_no, rh~currency,
           ri~rate_per_km, ri~loading_charges,
           ri~unloading_charges, ri~min_charge,
           t~rating
      FROM ztrn_rate_hdr AS rh
      INNER JOIN ztrn_rate_itm AS ri
        ON rh~rate_id = ri~rate_id
      LEFT JOIN ztrn_transporter AS t
        ON rh~bp_no = t~bp_no
      INTO TABLE @DATA(lt_rates)
     WHERE ri~route_id = @iv_route_id
       AND ri~truck_type = @iv_truck_type
       AND rh~valid_from <= @lv_date
       AND ( rh~valid_to >= @lv_date OR rh~valid_to IS INITIAL )
       AND rh~status = 'A'.

    " Convert to output structure
    LOOP AT lt_rates INTO DATA(ls_rate).
      APPEND VALUE #(
        rate_id         = ls_rate-rate_id
        bp_no           = ls_rate-bp_no
        rate_per_km     = ls_rate-rate_per_km
        loading_charges = ls_rate-loading_charges
        unloading_charges = ls_rate-unloading_charges
        min_charge      = ls_rate-min_charge
        currency        = ls_rate-currency
        rating          = ls_rate-rating
      ) TO et_rates.
    ENDLOOP.

  ENDMETHOD.

  METHOD calculate_distance_cost.
    rv_cost = iv_rate_per_km * iv_distance.
  ENDMETHOD.

ENDCLASS.

