CLASS zcl_trn_mm_integration DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS: create_purchase_order
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
      EXPORTING
        ev_po_number    TYPE ebeln
        ev_po_item      TYPE ebelp
      RETURNING
        VALUE(rv_success) TYPE abap_bool
      RAISING
        cx_root.

    METHODS: update_on_gr
      IMPORTING
        iv_po_number    TYPE ebeln
        iv_po_item      TYPE ebelp
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

    METHODS: link_po_to_order
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
        iv_po_number    TYPE ebeln
        iv_po_item      TYPE ebelp
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS: get_order_data
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
      EXPORTING
        es_order_hdr    TYPE ztrn_order_hdr
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

ENDCLASS.

CLASS zcl_trn_mm_integration IMPLEMENTATION.

  METHOD create_purchase_order.
    DATA: ls_order_hdr TYPE ztrn_order_hdr,
          ls_poheader  TYPE bapimepoheader,
          ls_poheaderx TYPE bapimepoheaderx,
          lt_poitems    TYPE TABLE OF bapimepoitem,
          ls_poitem     TYPE bapimepoitem,
          lt_poitemx    TYPE TABLE OF bapimepoitemx,
          ls_poitemx    TYPE bapimepoitemx,
          lt_return    TYPE TABLE OF bapiret2,
          lv_po_number  TYPE ebeln.

    CLEAR: ev_po_number, ev_po_item, rv_success.

    " Get order data
    get_order_data(
      EXPORTING
        iv_frt_order_no = iv_frt_order_no
      IMPORTING
        es_order_hdr    = ls_order_hdr
    ).

    IF ls_order_hdr IS INITIAL OR ls_order_hdr-bp_no IS INITIAL.
      RETURN.
    ENDIF.

    " Prepare PO header
    CLEAR ls_poheader.
    ls_poheader-doc_type = 'NB'. " Standard PO
    ls_poheader-vendor = ls_order_hdr-bp_no.
    ls_poheader-purch_org = '1000'. " To be configured
    ls_poheader-pur_group = '001'. " To be configured
    ls_poheader-currency = ls_order_hdr-currency.
    ls_poheader-doc_date = sy-datum.

    CLEAR ls_poheaderx.
    ls_poheaderx-doc_type = abap_true.
    ls_poheaderx-vendor = abap_true.
    ls_poheaderx-purch_org = abap_true.
    ls_poheaderx-pur_group = abap_true.
    ls_poheaderx-currency = abap_true.
    ls_poheaderx-doc_date = abap_true.

    " Prepare PO item
    CLEAR ls_poitem.
    ls_poitem-po_item = '10'.
    ls_poitem-material = 'FREIGHT'. " Freight material (to be configured)
    ls_poitem-plant = '1000'. " To be configured
    ls_poitem-quantity = 1.
    ls_poitem-po_unit = 'EA'.
    ls_poitem-net_price = ls_order_hdr-total_cost.
    ls_poitem-price_unit = 1.
    ls_poitem-short_text = |Freight Order { iv_frt_order_no }|.
    APPEND ls_poitem TO lt_poitems.

    CLEAR ls_poitemx.
    ls_poitemx-po_item = '10'.
    ls_poitemx-material = abap_true.
    ls_poitemx-plant = abap_true.
    ls_poitemx-quantity = abap_true.
    ls_poitemx-po_unit = abap_true.
    ls_poitemx-net_price = abap_true.
    ls_poitemx-price_unit = abap_true.
    ls_poitemx-short_text = abap_true.
    APPEND ls_poitemx TO lt_poitemx.

    " Create PO using BAPI
    CALL FUNCTION 'BAPI_PO_CREATE1'
      EXPORTING
        poheader         = ls_poheader
        poheaderx        = ls_poheaderx
      IMPORTING
        exppurchaseorder = lv_po_number
      TABLES
        poitem           = lt_poitems
        poitemx          = lt_poitemx
        return           = lt_return.

    " Check for errors
    READ TABLE lt_return TRANSPORTING NO FIELDS
      WITH KEY type = 'E'.
    IF sy-subrc = 0.
      RETURN.
    ENDIF.

    " Commit
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
      EXPORTING
        wait = abap_true.

    " Link PO to order
    link_po_to_order(
      iv_frt_order_no = iv_frt_order_no
      iv_po_number    = lv_po_number
      iv_po_item      = '10'
    ).

    ev_po_number = lv_po_number.
    ev_po_item = '10'.
    rv_success = abap_true.

  ENDMETHOD.

  METHOD update_on_gr.
    DATA: ls_order_hdr TYPE ztrn_order_hdr.

    " Find order linked to PO
    SELECT SINGLE *
      FROM ztrn_order_hdr
      INTO ls_order_hdr
     WHERE frt_order_no IN (
       SELECT frt_order_no
         FROM ztrn_order_hdr
        WHERE fi_doc_no = @iv_po_number
     ).

    IF ls_order_hdr IS INITIAL.
      RETURN.
    ENDIF.

    " Update order status to completed
    UPDATE ztrn_order_hdr
       SET status = 'C' " Completed
           changed_by = sy-uname
           changed_at = cl_abap_context_info=>get_system_time( )
     WHERE frt_order_no = ls_order_hdr-frt_order_no.

    rv_success = abap_true.

  ENDMETHOD.

  METHOD link_po_to_order.
    " Store PO reference in order (can be extended to add PO field)
    " For now, update a note or extend table structure
    UPDATE ztrn_order_hdr
       SET changed_by = sy-uname
           changed_at = cl_abap_context_info=>get_system_time( )
     WHERE frt_order_no = iv_frt_order_no.

    rv_success = abap_true.

  ENDMETHOD.

  METHOD get_order_data.
    CLEAR: es_order_hdr, rv_success.

    SELECT SINGLE *
      FROM ztrn_order_hdr
      INTO es_order_hdr
     WHERE frt_order_no = iv_frt_order_no.

    IF es_order_hdr IS NOT INITIAL.
      rv_success = abap_true.
    ENDIF.

  ENDMETHOD.

ENDCLASS.

