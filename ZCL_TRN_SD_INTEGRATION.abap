CLASS zcl_trn_sd_integration DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS: create_freight_order_from_delivery
      IMPORTING
        iv_delivery_no TYPE vbeln_va
      EXPORTING
        ev_frt_order_no TYPE ztrn_frt_order_no
      RETURNING
        VALUE(rv_success) TYPE abap_bool
      RAISING
        cx_root.

    METHODS: link_shipment_to_order
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
        iv_shipment_no  TYPE vttk_tknum
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

    METHODS: update_on_pgi
      IMPORTING
        iv_delivery_no TYPE vbeln_va
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS: get_delivery_data
      IMPORTING
        iv_delivery_no TYPE vbeln_va
      EXPORTING
        es_delivery    TYPE likp
        et_items       TYPE TABLE
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

ENDCLASS.

CLASS zcl_trn_sd_integration IMPLEMENTATION.

  METHOD create_freight_order_from_delivery.
    DATA: ls_delivery TYPE likp,
          lt_items TYPE TABLE OF lips,
          ls_order_hdr TYPE ztrn_order_hdr,
          ls_order_itm TYPE ztrn_order_itm,
          lv_order_no TYPE ztrn_frt_order_no,
          lv_item_no TYPE ztrn_item_no.

    CLEAR: ev_frt_order_no, rv_success.

    " Get delivery data
    get_delivery_data(
      EXPORTING
        iv_delivery_no = iv_delivery_no
      IMPORTING
        es_delivery    = ls_delivery
        et_items       = lt_items
    ).

    IF ls_delivery IS INITIAL.
      RETURN.
    ENDIF.

    " Generate order number
    CALL FUNCTION 'NUMBER_GET_NEXT'
      EXPORTING
        nr_range_nr = '01'
        object      = 'ZTRN_ORDER'
      IMPORTING
        number      = lv_order_no
      EXCEPTIONS
        OTHERS      = 1.

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    " Create order header
    ls_order_hdr-frt_order_no = lv_order_no.
    ls_order_hdr-order_date = sy-datum.
    ls_order_hdr-status = 'I'. " Initial
    ls_order_hdr-sd_delivery = iv_delivery_no.
    ls_order_hdr-currency = ls_delivery-waerk.
    ls_order_hdr-created_by = sy-uname.
    ls_order_hdr-created_at = cl_abap_context_info=>get_system_time( ).

    INSERT ztrn_order_hdr FROM ls_order_hdr.

    " Create order items
    lv_item_no = 10.
    LOOP AT lt_items INTO DATA(ls_item).
      CLEAR ls_order_itm.
      ls_order_itm-frt_order_no = lv_order_no.
      ls_order_itm-item_no = lv_item_no.
      ls_order_itm-material = ls_item-matnr.
      ls_order_itm-qty = ls_item-lfimg.
      ls_order_itm-unit = ls_item-meins.
      ls_order_itm-weight = ls_item-brgew.
      ls_order_itm-weight_unit = ls_item-gewei.
      ls_order_itm-created_by = sy-uname.
      ls_order_itm-created_at = cl_abap_context_info=>get_system_time( ).

      INSERT ztrn_order_itm FROM ls_order_itm.
      ADD 10 TO lv_item_no.
    ENDLOOP.

    ev_frt_order_no = lv_order_no.
    rv_success = abap_true.

  ENDMETHOD.

  METHOD link_shipment_to_order.
    UPDATE ztrn_order_hdr
       SET sd_shipment = iv_shipment_no
           changed_by  = sy-uname
           changed_at  = cl_abap_context_info=>get_system_time( )
     WHERE frt_order_no = iv_frt_order_no.

    IF sy-subrc = 0.
      rv_success = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD update_on_pgi.
    DATA: ls_order_hdr TYPE ztrn_order_hdr,
          lo_fi_posting TYPE REF TO zcl_trn_fi_posting.

    " Get freight order for delivery
    SELECT SINGLE *
      FROM ztrn_order_hdr
      INTO ls_order_hdr
     WHERE sd_delivery = iv_delivery_no.

    IF ls_order_hdr IS INITIAL.
      RETURN.
    ENDIF.

    " Update status to completed
    UPDATE ztrn_order_hdr
       SET status = 'C' " Completed
           changed_by = sy-uname
           changed_at = cl_abap_context_info=>get_system_time( )
     WHERE frt_order_no = ls_order_hdr-frt_order_no.

    " Post actual cost
    CREATE OBJECT lo_fi_posting.
    lo_fi_posting->post_actual_cost(
      EXPORTING
        iv_frt_order_no = ls_order_hdr-frt_order_no
    ).

    rv_success = abap_true.

  ENDMETHOD.

  METHOD get_delivery_data.
    CLEAR: es_delivery, et_items, rv_success.

    SELECT SINGLE *
      FROM likp
      INTO es_delivery
     WHERE vbeln = iv_delivery_no.

    IF es_delivery IS INITIAL.
      RETURN.
    ENDIF.

    SELECT *
      FROM lips
      INTO TABLE et_items
     WHERE vbeln = iv_delivery_no.

    rv_success = abap_true.

  ENDMETHOD.

ENDCLASS.

