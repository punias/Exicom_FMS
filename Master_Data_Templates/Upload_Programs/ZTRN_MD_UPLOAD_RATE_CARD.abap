*&---------------------------------------------------------------------*
*& Report ZTRN_MD_UPLOAD_RATE_CARD
*&---------------------------------------------------------------------*
*& Upload Rate Card Master Data from CSV/Excel
*&---------------------------------------------------------------------*
REPORT ztrn_md_upload_rate_card.

TYPES: BEGIN OF ty_rate_hdr,
         rate_id     TYPE ztrn_rate_id,
         bp_no       TYPE bu_partner,
         valid_from  TYPE dats,
         valid_to    TYPE dats,
         currency    TYPE waers,
         status      TYPE ztrn_rate_status,
       END OF ty_rate_hdr.

TYPES: BEGIN OF ty_rate_itm,
         rate_id         TYPE ztrn_rate_id,
         item_no         TYPE ztrn_item_no,
         route_id        TYPE ztrn_route_id,
         truck_type      TYPE ztrn_truck_type_code,
         rate_per_km     TYPE ztrn_rate_per_km,
         loading_charges TYPE ztrn_amount,
         unloading_charges TYPE ztrn_amount,
         min_charge      TYPE ztrn_amount,
       END OF ty_rate_itm.

DATA: gt_rate_hdr TYPE TABLE OF ty_rate_hdr,
      gs_rate_hdr TYPE ty_rate_hdr,
      gt_rate_itm TYPE TABLE OF ty_rate_itm,
      gs_rate_itm TYPE ty_rate_itm,
      gv_count_hdr TYPE i,
      gv_count_itm TYPE i,
      gv_error TYPE abap_bool.

PARAMETERS: p_file_hdr TYPE localfile OBLIGATORY,
            p_file_itm TYPE localfile OBLIGATORY.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_file_hdr.
  CALL FUNCTION 'F4_FILENAME'
    EXPORTING
      program_name  = syst-repid
      dynpro_number = syst-dynnr
      field_name    = 'P_FILE_HDR'
    IMPORTING
      file_name     = p_file_hdr.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_file_itm.
  CALL FUNCTION 'F4_FILENAME'
    EXPORTING
      program_name  = syst-repid
      dynpro_number = syst-dynnr
      field_name    = 'P_FILE_ITM'
    IMPORTING
      file_name     = p_file_itm.

START-OF-SELECTION.

  " Upload Rate Card Header
  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename                = p_file_hdr
      filetype                = 'ASC'
      has_field_separator     = 'X'
    TABLES
      data_tab                = gt_rate_hdr
    EXCEPTIONS
      OTHERS                  = 17.

  IF sy-subrc = 0.
    DELETE gt_rate_hdr INDEX 1. " Skip header

    LOOP AT gt_rate_hdr INTO gs_rate_hdr.
      INSERT ztrn_rate_hdr FROM VALUE #(
        client          = sy-mandt
        rate_id         = gs_rate_hdr-rate_id
        bp_no           = gs_rate_hdr-bp_no
        valid_from      = gs_rate_hdr-valid_from
        valid_to        = gs_rate_hdr-valid_to
        currency        = gs_rate_hdr-currency
        status          = gs_rate_hdr-status
        created_by      = sy-uname
        created_at      = cl_abap_context_info=>get_system_time( )
        changed_by      = sy-uname
        changed_at      = cl_abap_context_info=>get_system_time( )
      ).

      IF sy-subrc = 0.
        ADD 1 TO gv_count_hdr.
      ELSE.
        gv_error = abap_true.
        WRITE: / 'Error inserting rate header:', gs_rate_hdr-rate_id.
      ENDIF.
    ENDLOOP.
  ENDIF.

  " Upload Rate Card Items
  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename                = p_file_itm
      filetype                = 'ASC'
      has_field_separator     = 'X'
    TABLES
      data_tab                = gt_rate_itm
    EXCEPTIONS
      OTHERS                  = 17.

  IF sy-subrc = 0.
    DELETE gt_rate_itm INDEX 1. " Skip header

    LOOP AT gt_rate_itm INTO gs_rate_itm.
      INSERT ztrn_rate_itm FROM VALUE #(
        client          = sy-mandt
        rate_id         = gs_rate_itm-rate_id
        item_no         = gs_rate_itm-item_no
        route_id        = gs_rate_itm-route_id
        truck_type      = gs_rate_itm-truck_type
        rate_per_km     = gs_rate_itm-rate_per_km
        loading_charges = gs_rate_itm-loading_charges
        unloading_charges = gs_rate_itm-unloading_charges
        min_charge      = gs_rate_itm-min_charge
        created_by      = sy-uname
        created_at      = cl_abap_context_info=>get_system_time( )
        changed_by      = sy-uname
        changed_at      = cl_abap_context_info=>get_system_time( )
      ).

      IF sy-subrc = 0.
        ADD 1 TO gv_count_itm.
      ELSE.
        gv_error = abap_true.
        WRITE: / 'Error inserting rate item:', gs_rate_itm-rate_id, gs_rate_itm-item_no.
      ENDIF.
    ENDLOOP.
  ENDIF.

  IF gv_error = abap_false.
    COMMIT WORK.
    WRITE: / 'Successfully uploaded', gv_count_hdr, 'rate headers and', gv_count_itm, 'rate items'.
  ELSE.
    ROLLBACK WORK.
    WRITE: / 'Upload completed with errors. Please check.'.
  ENDIF.

