*&---------------------------------------------------------------------*
*& Report ZTRN_MD_UPLOAD_ROUTE
*&---------------------------------------------------------------------*
*& Upload Route Master Data from CSV/Excel
*&---------------------------------------------------------------------*
REPORT ztrn_md_upload_route.

TYPES: BEGIN OF ty_route_hdr,
         route_id          TYPE ztrn_route_id,
         route_desc        TYPE ztrn_route_desc,
         source_loc        TYPE ztrn_location,
         source_loc_desc   TYPE ztrn_location_desc,
         dest_loc          TYPE ztrn_location,
         dest_loc_desc     TYPE ztrn_location_desc,
         active            TYPE abap_boolean,
       END OF ty_route_hdr.

TYPES: BEGIN OF ty_route_dist,
         route_id          TYPE ztrn_route_id,
         dist_km           TYPE ztrn_distance_km,
         transit_days      TYPE ztrn_transit_days,
         route_type        TYPE ztrn_route_type,
         toll_charges      TYPE ztrn_amount,
       END OF ty_route_dist.

DATA: gt_route_hdr TYPE TABLE OF ty_route_hdr,
      gs_route_hdr TYPE ty_route_hdr,
      gt_route_dist TYPE TABLE OF ty_route_dist,
      gs_route_dist TYPE ty_route_dist,
      gv_file TYPE string,
      gv_count TYPE i,
      gv_error TYPE abap_bool.

PARAMETERS: p_file TYPE localfile OBLIGATORY.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_file.
  CALL FUNCTION 'F4_FILENAME'
    EXPORTING
      program_name  = syst-repid
      dynpro_number = syst-dynnr
      field_name    = 'P_FILE'
    IMPORTING
      file_name     = p_file.

START-OF-SELECTION.

  " Read CSV file
  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename                = p_file
      filetype                = 'ASC'
      has_field_separator     = 'X'
    TABLES
      data_tab                = gt_route_hdr
    EXCEPTIONS
      file_open_error         = 1
      file_read_error         = 2
      no_batch                = 3
      gui_refuse_filetransfer = 4
      invalid_type            = 5
      no_authority            = 6
      unknown_error           = 7
      bad_data_format         = 8
      header_not_allowed      = 9
      separator_not_allowed   = 10
      header_too_long         = 11
      unknown_dp_error        = 12
      access_denied           = 13
      dp_out_of_memory        = 14
      disk_full               = 15
      dp_timeout              = 16
      OTHERS                  = 17.

  IF sy-subrc <> 0.
    MESSAGE 'Error reading file' TYPE 'E'.
    RETURN.
  ENDIF.

  " Skip header row
  DELETE gt_route_hdr INDEX 1.

  " Upload route header data
  LOOP AT gt_route_hdr INTO gs_route_hdr.
    " Convert active flag
    IF gs_route_hdr-active = 'X' OR gs_route_hdr-active = 'x'.
      gs_route_hdr-active = abap_true.
    ELSE.
      gs_route_hdr-active = abap_false.
    ENDIF.

    " Insert into database
    INSERT ztrn_route_hdr FROM VALUE #(
      client          = sy-mandt
      route_id        = gs_route_hdr-route_id
      route_desc      = gs_route_hdr-route_desc
      source_loc      = gs_route_hdr-source_loc
      source_loc_desc = gs_route_hdr-source_loc_desc
      dest_loc        = gs_route_hdr-dest_loc
      dest_loc_desc   = gs_route_hdr-dest_loc_desc
      active          = gs_route_hdr-active
      created_by      = sy-uname
      created_at      = cl_abap_context_info=>get_system_time( )
      changed_by      = sy-uname
      changed_at      = cl_abap_context_info=>get_system_time( )
    ).

    IF sy-subrc = 0.
      ADD 1 TO gv_count.
    ELSE.
      gv_error = abap_true.
      WRITE: / 'Error inserting route:', gs_route_hdr-route_id.
    ENDIF.
  ENDLOOP.

  IF gv_error = abap_false.
    COMMIT WORK.
    WRITE: / 'Successfully uploaded', gv_count, 'routes'.
  ELSE.
    ROLLBACK WORK.
    WRITE: / 'Upload completed with errors. Please check.'.
  ENDIF.

