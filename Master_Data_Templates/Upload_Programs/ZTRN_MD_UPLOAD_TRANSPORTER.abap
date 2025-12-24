*&---------------------------------------------------------------------*
*& Report ZTRN_MD_UPLOAD_TRANSPORTER
*&---------------------------------------------------------------------*
*& Upload Transporter Master Data from CSV/Excel
*&---------------------------------------------------------------------*
REPORT ztrn_md_upload_transporter.

TYPES: BEGIN OF ty_transporter,
         bp_no          TYPE bu_partner,
         gst_no         TYPE ztrn_gst_no,
         pan_no         TYPE ztrn_pan_no,
         fleet_size     TYPE ztrn_fleet_size,
         rating         TYPE ztrn_rating,
         active         TYPE abap_boolean,
         contact_person TYPE ztrn_contact_person,
         contact_phone  TYPE ztrn_contact_phone,
         contact_email  TYPE ztrn_contact_email,
       END OF ty_transporter.

DATA: gt_transporter TYPE TABLE OF ty_transporter,
      gs_transporter TYPE ty_transporter,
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
      data_tab                = gt_transporter
    EXCEPTIONS
      OTHERS                  = 17.

  IF sy-subrc <> 0.
    MESSAGE 'Error reading file' TYPE 'E'.
    RETURN.
  ENDIF.

  " Skip header row
  DELETE gt_transporter INDEX 1.

  " Upload transporter data
  LOOP AT gt_transporter INTO gs_transporter.
    " Convert active flag
    IF gs_transporter-active = 'X' OR gs_transporter-active = 'x'.
      gs_transporter-active = abap_true.
    ELSE.
      gs_transporter-active = abap_false.
    ENDIF.

    " Verify BP exists (should be created in BP first)
    SELECT SINGLE businesspartner
      FROM I_BusinessPartner
      INTO @DATA(lv_bp_no)
     WHERE BusinessPartner = @gs_transporter-bp_no.

    IF sy-subrc <> 0.
      WRITE: / 'Warning: BP', gs_transporter-bp_no, 'does not exist. Please create in BP first.'.
      CONTINUE.
    ENDIF.

    " Insert into database
    INSERT ztrn_transporter FROM VALUE #(
      client          = sy-mandt
      bp_no           = gs_transporter-bp_no
      gst_no          = gs_transporter-gst_no
      pan_no          = gs_transporter-pan_no
      fleet_size      = gs_transporter-fleet_size
      rating          = gs_transporter-rating
      active          = gs_transporter-active
      contact_person  = gs_transporter-contact_person
      contact_phone   = gs_transporter-contact_phone
      contact_email   = gs_transporter-contact_email
      created_by      = sy-uname
      created_at      = cl_abap_context_info=>get_system_time( )
      changed_by      = sy-uname
      changed_at      = cl_abap_context_info=>get_system_time( )
    ).

    IF sy-subrc = 0.
      ADD 1 TO gv_count.
    ELSE.
      gv_error = abap_true.
      WRITE: / 'Error inserting transporter:', gs_transporter-bp_no.
    ENDIF.
  ENDLOOP.

  IF gv_error = abap_false.
    COMMIT WORK.
    WRITE: / 'Successfully uploaded', gv_count, 'transporters'.
  ELSE.
    ROLLBACK WORK.
    WRITE: / 'Upload completed with errors. Please check.'.
  ENDIF.

