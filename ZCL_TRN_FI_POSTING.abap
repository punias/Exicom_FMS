CLASS zcl_trn_fi_posting DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_fi_document,
             doc_no      TYPE belnr_d,
             fisc_year   TYPE gjahr,
             doc_type    TYPE blart,
             posting_date TYPE budat,
             doc_date    TYPE bldat,
             currency    TYPE waers,
             header_text TYPE sgtxt,
           END OF ty_fi_document.

    METHODS: post_freight_accrual
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
      EXPORTING
        es_document     TYPE ty_fi_document
      RETURNING
        VALUE(rv_success) TYPE abap_bool
      RAISING
        cx_root.

    METHODS: post_actual_cost
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
      EXPORTING
        es_document     TYPE ty_fi_document
      RETURNING
        VALUE(rv_success) TYPE abap_bool
      RAISING
        cx_root.

    METHODS: reverse_accrual
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
        iv_reason      TYPE string OPTIONAL
      RETURNING
        VALUE(rv_success) TYPE abap_bool
      RAISING
        cx_root.

  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS: get_order_data
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
      EXPORTING
        es_order_hdr    TYPE ztrn_order_hdr
        et_order_costs  TYPE TABLE
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

    METHODS: build_accrual_document
      IMPORTING
        is_order_hdr    TYPE ztrn_order_hdr
        it_order_costs  TYPE TABLE
      EXPORTING
        et_items        TYPE TABLE
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

    METHODS: build_actual_document
      IMPORTING
        is_order_hdr    TYPE ztrn_order_hdr
        it_order_costs  TYPE TABLE
      EXPORTING
        et_items        TYPE TABLE
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

ENDCLASS.

CLASS zcl_trn_fi_posting IMPLEMENTATION.

  METHOD post_freight_accrual.
    DATA: ls_order_hdr TYPE ztrn_order_hdr,
          lt_order_costs TYPE TABLE OF ztrn_order_cost,
          lt_items TYPE TABLE OF bapiache09,
          ls_item TYPE bapiache09,
          ls_docheader TYPE bapiache09,
          lt_return TYPE TABLE OF bapiret2,
          lv_doc_no TYPE belnr_d,
          lv_fisc_year TYPE gjahr.

    CLEAR: es_document, rv_success.

    " Get order data
    get_order_data(
      EXPORTING
        iv_frt_order_no = iv_frt_order_no
      IMPORTING
        es_order_hdr    = ls_order_hdr
        et_order_costs  = lt_order_costs
    ).

    IF ls_order_hdr IS INITIAL.
      RETURN.
    ENDIF.

    " Check if already posted
    IF ls_order_hdr-fi_doc_no IS NOT INITIAL.
      RETURN.
    ENDIF.

    " Build document items
    build_accrual_document(
      EXPORTING
        is_order_hdr   = ls_order_hdr
        it_order_costs = lt_order_costs
      IMPORTING
        et_items       = lt_items
    ).

    IF lt_items IS INITIAL.
      RETURN.
    ENDIF.

    " Prepare document header
    CLEAR ls_docheader.
    ls_docheader-obj_type = 'BKPFF'.
    ls_docheader-username = sy-uname.
    ls_docheader-header_txt = |Freight Accrual - Order { iv_frt_order_no }|.

    " Post document using BAPI
    CALL FUNCTION 'BAPI_ACC_DOCUMENT_POST'
      EXPORTING
        documentheader = ls_docheader
      IMPORTING
        obj_key        = DATA(ls_obj_key)
      TABLES
        accountgl     = lt_items
        return        = lt_return.

    " Check for errors
    READ TABLE lt_return TRANSPORTING NO FIELDS
      WITH KEY type = 'E'.
    IF sy-subrc = 0.
      " Error occurred
      RETURN.
    ENDIF.

    " Commit
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
      EXPORTING
        wait = abap_true.

    " Update order header with FI document
    lv_doc_no = ls_obj_key-obj_key(10).
    lv_fisc_year = sy-datum(4).

    UPDATE ztrn_order_hdr
       SET fi_doc_no    = lv_doc_no
           fi_fisc_year = lv_fisc_year
           changed_by   = sy-uname
           changed_at   = cl_abap_context_info=>get_system_time( )
     WHERE frt_order_no = iv_frt_order_no.

    " Return document info
    es_document-doc_no = lv_doc_no.
    es_document-fisc_year = lv_fisc_year.
    es_document-doc_type = 'AB'.
    es_document-posting_date = sy-datum.
    es_document-doc_date = sy-datum.
    es_document-currency = ls_order_hdr-currency.
    es_document-header_text = ls_docheader-header_txt.

    rv_success = abap_true.

  ENDMETHOD.

  METHOD post_actual_cost.
    DATA: ls_order_hdr TYPE ztrn_order_hdr,
          lt_order_costs TYPE TABLE OF ztrn_order_cost,
          lt_items TYPE TABLE OF bapiache09,
          ls_docheader TYPE bapiache09,
          lt_return TYPE TABLE OF bapiret2,
          lv_doc_no TYPE belnr_d,
          lv_fisc_year TYPE gjahr.

    CLEAR: es_document, rv_success.

    " Get order data
    get_order_data(
      EXPORTING
        iv_frt_order_no = iv_frt_order_no
      IMPORTING
        es_order_hdr    = ls_order_hdr
        et_order_costs  = lt_order_costs
    ).

    IF ls_order_hdr IS INITIAL.
      RETURN.
    ENDIF.

    " Build document items
    build_actual_document(
      EXPORTING
        is_order_hdr   = ls_order_hdr
        it_order_costs = lt_order_costs
      IMPORTING
        et_items       = lt_items
    ).

    IF lt_items IS INITIAL.
      RETURN.
    ENDIF.

    " Prepare document header
    CLEAR ls_docheader.
    ls_docheader-obj_type = 'BKPFF'.
    ls_docheader-username = sy-uname.
    ls_docheader-header_txt = |Freight Actual Cost - Order { iv_frt_order_no }|.

    " Post document using BAPI
    CALL FUNCTION 'BAPI_ACC_DOCUMENT_POST'
      EXPORTING
        documentheader = ls_docheader
      IMPORTING
        obj_key        = DATA(ls_obj_key)
      TABLES
        accountgl     = lt_items
        return        = lt_return.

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

    " Return document info
    lv_doc_no = ls_obj_key-obj_key(10).
    lv_fisc_year = sy-datum(4).

    es_document-doc_no = lv_doc_no.
    es_document-fisc_year = lv_fisc_year.
    es_document-doc_type = 'AB'.
    es_document-posting_date = sy-datum.
    es_document-doc_date = sy-datum.
    es_document-currency = ls_order_hdr-currency.
    es_document-header_text = ls_docheader-header_txt.

    rv_success = abap_true.

  ENDMETHOD.

  METHOD reverse_accrual.
    " Implementation for reversing accrual
    " This would typically reverse the original accrual document
    rv_success = abap_true.
  ENDMETHOD.

  METHOD get_order_data.
    CLEAR: es_order_hdr, et_order_costs, rv_success.

    SELECT SINGLE *
      FROM ztrn_order_hdr
      INTO es_order_hdr
     WHERE frt_order_no = iv_frt_order_no.

    IF es_order_hdr IS INITIAL.
      RETURN.
    ENDIF.

    SELECT *
      FROM ztrn_order_cost
      INTO TABLE et_order_costs
     WHERE frt_order_no = iv_frt_order_no.

    rv_success = abap_true.

  ENDMETHOD.

  METHOD build_accrual_document.
    DATA: ls_item TYPE bapiacgl09,
          lv_amount TYPE bapiamount.

    CLEAR: et_items, rv_success.

    " Build accrual items
    " Debit: Freight Expense (Cost Element)
    " Credit: Accrual Account

    LOOP AT it_order_costs INTO DATA(ls_cost).
      CLEAR ls_item.

      " Debit entry - Cost Element
      IF ls_cost-cost_element IS NOT INITIAL.
        ls_item-itemno_acc = sy-tabix * 10.
        ls_item-gl_account = ls_cost-gl_account.
        ls_item-costcenter = is_order_hdr-cost_center.
        ls_item-amount = ls_cost-amount.
        ls_item-currency = ls_cost-currency.
        ls_item-item_text = |Freight Cost - { ls_cost-cost_type }|.
        APPEND ls_item TO et_items.
      ENDIF.

      " Credit entry - Accrual
      ls_item-itemno_acc = ( sy-tabix * 10 ) + 1.
      ls_item-gl_account = '200000'. " Accrual GL Account (to be configured)
      ls_item-amount = ls_cost-amount * -1. " Credit
      ls_item-currency = ls_cost-currency.
      ls_item-item_text = |Freight Accrual - { is_order_hdr-frt_order_no }|.
      APPEND ls_item TO et_items.
    ENDLOOP.

    rv_success = abap_true.

  ENDMETHOD.

  METHOD build_actual_document.
    DATA: ls_item TYPE bapiacgl09.

    CLEAR: et_items, rv_success.

    " Build actual cost document
    " Reverse accrual and post actual vendor invoice

    LOOP AT it_order_costs INTO DATA(ls_cost).
      CLEAR ls_item.

      " Debit: Reverse Accrual
      ls_item-itemno_acc = sy-tabix * 10.
      ls_item-gl_account = '200000'. " Accrual GL Account
      ls_item-amount = ls_cost-amount.
      ls_item-currency = ls_cost-currency.
      ls_item-item_text = |Reverse Accrual - { is_order_hdr-frt_order_no }|.
      APPEND ls_item TO et_items.

      " Credit: Vendor Account
      ls_item-itemno_acc = ( sy-tabix * 10 ) + 1.
      ls_item-gl_account = '210000'. " Vendor GL Account (to be configured)
      ls_item-amount = ls_cost-amount * -1.
      ls_item-currency = ls_cost-currency.
      ls_item-item_text = |Vendor Payment - { is_order_hdr-bp_no }|.
      APPEND ls_item TO et_items.
    ENDLOOP.

    rv_success = abap_true.

  ENDMETHOD.

ENDCLASS.

