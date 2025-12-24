*&---------------------------------------------------------------------*
*& Report ZTRN_MD_UPLOAD_TRUCK_TYPE
*&---------------------------------------------------------------------*
*& Upload Truck Type Master Data from CSV/Excel
*&---------------------------------------------------------------------*
REPORT ztrn_md_upload_truck_type.

TYPES: BEGIN OF ty_truck_type,
         truck_type      TYPE ztrn_truck_type_code,
         truck_type_desc TYPE ztrn_truck_type_desc,
         capacity_ton    TYPE ztrn_capacity_ton,
         capacity_cbm    TYPE ztrn_capacity_cbm,
         active          TYPE abap_boolean,
       END OF ty_truck_type.

DATA: gt_truck_type TYPE TABLE OF ty_truck_type,
      gs_truck_type TYPE ty_truck_type,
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
      data_tab                = gt_truck_type
    EXCEPTIONS
      OTHERS                  = 17.

  IF sy-subrc <> 0.
    MESSAGE 'Error reading file' TYPE 'E'.
    RETURN.
  ENDIF.

  " Skip header row
  DELETE gt_truck_type INDEX 1.

  " Upload truck type data
  LOOP AT gt_truck_type INTO gs_truck_type.
    " Convert active flag
    IF gs_truck_type-active = 'X' OR gs_truck_type-active = 'x'.
      gs_truck_type-active = abap_true.
    ELSE.
      gs_truck_type-active = abap_false.
    ENDIF.

    " Insert into database
    INSERT ztrn_truck_type FROM VALUE #(
      client          = sy-mandt
      truck_type      = gs_truck_type-truck_type
      truck_type_desc = gs_truck_type-truck_type_desc
      capacity_ton    = gs_truck_type-capacity_ton
      capacity_cbm    = gs_truck_type-capacity_cbm
      active          = gs_truck_type-active
      created_by      = sy-uname
      created_at      = cl_abap_context_info=>get_system_time( )
      changed_by      = sy-uname
      changed_at      = cl_abap_context_info=>get_system_time( )
    ).

    IF sy-subrc = 0.
      ADD 1 TO gv_count.
    ELSE.
      gv_error = abap_true.
      WRITE: / 'Error inserting truck type:', gs_truck_type-truck_type.
    ENDIF.
  ENDLOOP.

  IF gv_error = abap_false.
    COMMIT WORK.
    WRITE: / 'Successfully uploaded', gv_count, 'truck types'.
  ELSE.
    ROLLBACK WORK.
    WRITE: / 'Upload completed with errors. Please check.'.
  ENDIF.

