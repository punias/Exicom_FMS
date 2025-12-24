*&---------------------------------------------------------------------*
*& Report ZTRN_MD_UPLOAD_ALL
*&---------------------------------------------------------------------*
*& Consolidated Master Data Upload Program
*& Uploads all master data in correct sequence
*&---------------------------------------------------------------------*
REPORT ztrn_md_upload_all.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
PARAMETERS: p_truck TYPE localfile,
            p_route TYPE localfile,
            p_route_dist TYPE localfile,
            p_trans TYPE localfile,
            p_rate_hdr TYPE localfile,
            p_rate_itm TYPE localfile.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-002.
PARAMETERS: p_test AS CHECKBOX DEFAULT 'X'.
SELECTION-SCREEN END OF BLOCK b2.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_truck.
  PERFORM f4_filename USING 'P_TRUCK'.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_route.
  PERFORM f4_filename USING 'P_ROUTE'.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_route_dist.
  PERFORM f4_filename USING 'P_ROUTE_DIST'.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_trans.
  PERFORM f4_filename USING 'P_TRANS'.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_rate_hdr.
  PERFORM f4_filename USING 'P_RATE_HDR'.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_rate_itm.
  PERFORM f4_filename USING 'P_RATE_ITM'.

INITIALIZATION.
  TEXT-001 = 'Master Data Files'.
  TEXT-002 = 'Options'.

START-OF-SELECTION.

  DATA: lv_error TYPE abap_bool,
        lv_count TYPE i.

  WRITE: / '=== Freight Management System - Master Data Upload ===',
         /.

  " Step 1: Upload Truck Types
  IF p_truck IS NOT INITIAL.
    WRITE: / 'Step 1: Uploading Truck Types...'.
    PERFORM upload_truck_type USING p_truck
                              CHANGING lv_error lv_count.
    IF lv_error = abap_false.
      WRITE: / '  Success: Uploaded', lv_count, 'truck types'.
    ELSE.
      WRITE: / '  Error: Failed to upload truck types'.
      EXIT.
    ENDIF.
  ENDIF.

  " Step 2: Upload Routes
  IF p_route IS NOT INITIAL.
    WRITE: / 'Step 2: Uploading Routes...'.
    PERFORM upload_route USING p_route
                         CHANGING lv_error lv_count.
    IF lv_error = abap_false.
      WRITE: / '  Success: Uploaded', lv_count, 'routes'.
    ELSE.
      WRITE: / '  Error: Failed to upload routes'.
      EXIT.
    ENDIF.
  ENDIF.

  " Step 2b: Upload Route Distances
  IF p_route_dist IS NOT INITIAL.
    WRITE: / 'Step 2b: Uploading Route Distances...'.
    PERFORM upload_route_dist USING p_route_dist
                              CHANGING lv_error lv_count.
    IF lv_error = abap_false.
      WRITE: / '  Success: Uploaded', lv_count, 'route distances'.
    ELSE.
      WRITE: / '  Error: Failed to upload route distances'.
    ENDIF.
  ENDIF.

  " Step 3: Upload Transporters
  IF p_trans IS NOT INITIAL.
    WRITE: / 'Step 3: Uploading Transporters...'.
    PERFORM upload_transporter USING p_trans
                               CHANGING lv_error lv_count.
    IF lv_error = abap_false.
      WRITE: / '  Success: Uploaded', lv_count, 'transporters'.
    ELSE.
      WRITE: / '  Error: Failed to upload transporters'.
      EXIT.
    ENDIF.
  ENDIF.

  " Step 4: Upload Rate Card Headers
  IF p_rate_hdr IS NOT INITIAL.
    WRITE: / 'Step 4: Uploading Rate Card Headers...'.
    PERFORM upload_rate_hdr USING p_rate_hdr
                            CHANGING lv_error lv_count.
    IF lv_error = abap_false.
      WRITE: / '  Success: Uploaded', lv_count, 'rate card headers'.
    ELSE.
      WRITE: / '  Error: Failed to upload rate card headers'.
      EXIT.
    ENDIF.
  ENDIF.

  " Step 5: Upload Rate Card Items
  IF p_rate_itm IS NOT INITIAL.
    WRITE: / 'Step 5: Uploading Rate Card Items...'.
    PERFORM upload_rate_itm USING p_rate_itm
                            CHANGING lv_error lv_count.
    IF lv_error = abap_false.
      WRITE: / '  Success: Uploaded', lv_count, 'rate card items'.
    ELSE.
      WRITE: / '  Error: Failed to upload rate card items'.
    ENDIF.
  ENDIF.

  IF p_test = abap_false.
    COMMIT WORK.
    WRITE: /,
           / '=== Upload Complete ===',
           / 'All data has been committed to database.'.
  ELSE.
    ROLLBACK WORK.
    WRITE: /,
           / '=== Test Mode - No Data Committed ===',
           / 'Set "Test Mode" to unchecked to commit data.'.
  ENDIF.

*&---------------------------------------------------------------------*
*& Form f4_filename
*&---------------------------------------------------------------------*
FORM f4_filename USING p_fieldname TYPE string.
  DATA: lv_file TYPE localfile.

  CALL FUNCTION 'F4_FILENAME'
    EXPORTING
      program_name  = syst-repid
      dynpro_number = syst-dynnr
      field_name    = p_fieldname
    IMPORTING
      file_name     = lv_file.

  CASE p_fieldname.
    WHEN 'P_TRUCK'.
      p_truck = lv_file.
    WHEN 'P_ROUTE'.
      p_route = lv_file.
    WHEN 'P_ROUTE_DIST'.
      p_route_dist = lv_file.
    WHEN 'P_TRANS'.
      p_trans = lv_file.
    WHEN 'P_RATE_HDR'.
      p_rate_hdr = lv_file.
    WHEN 'P_RATE_ITM'.
      p_rate_itm = lv_file.
  ENDCASE.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form upload_truck_type
*&---------------------------------------------------------------------*
FORM upload_truck_type USING p_file TYPE localfile
                       CHANGING p_error TYPE abap_bool
                                p_count TYPE i.

  TYPES: BEGIN OF ty_truck_type,
           truck_type      TYPE string,
           truck_type_desc TYPE string,
           capacity_ton    TYPE string,
           capacity_cbm    TYPE string,
           active          TYPE string,
         END OF ty_truck_type.

  DATA: lt_data TYPE TABLE OF string,
        ls_data TYPE string,
        ls_truck TYPE ty_truck_type,
        lv_tabix TYPE sy-tabix.

  CLEAR: p_error, p_count.

  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename = p_file
      filetype = 'ASC'
    TABLES
      data_tab = lt_data
    EXCEPTIONS
      OTHERS   = 1.

  IF sy-subrc <> 0.
    p_error = abap_true.
    RETURN.
  ENDIF.

  " Skip header
  DELETE lt_data INDEX 1.

  LOOP AT lt_data INTO ls_data.
    lv_tabix = sy-tabix.
    SPLIT ls_data AT ',' INTO ls_truck-truck_type
                                ls_truck-truck_type_desc
                                ls_truck-capacity_ton
                                ls_truck-capacity_cbm
                                ls_truck-active.

    INSERT ztrn_truck_type FROM VALUE #(
      client          = sy-mandt
      truck_type      = ls_truck-truck_type
      truck_type_desc = ls_truck-truck_type_desc
      capacity_ton    = ls_truck-capacity_ton
      capacity_cbm    = ls_truck-capacity_cbm
      active          = COND #( WHEN ls_truck-active = 'X' THEN abap_true ELSE abap_false )
      created_by      = sy-uname
      created_at      = cl_abap_context_info=>get_system_time( )
      changed_by      = sy-uname
      changed_at      = cl_abap_context_info=>get_system_time( )
    ).

    IF sy-subrc = 0.
      ADD 1 TO p_count.
    ELSE.
      p_error = abap_true.
    ENDIF.
  ENDLOOP.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form upload_route
*&---------------------------------------------------------------------*
FORM upload_route USING p_file TYPE localfile
                   CHANGING p_error TYPE abap_bool
                            p_count TYPE i.

  TYPES: BEGIN OF ty_route,
           route_id        TYPE string,
           route_desc      TYPE string,
           source_loc      TYPE string,
           source_loc_desc TYPE string,
           dest_loc        TYPE string,
           dest_loc_desc   TYPE string,
           active          TYPE string,
         END OF ty_route.

  DATA: lt_data TYPE TABLE OF string,
        ls_data TYPE string,
        ls_route TYPE ty_route.

  CLEAR: p_error, p_count.

  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename = p_file
      filetype = 'ASC'
    TABLES
      data_tab = lt_data
    EXCEPTIONS
      OTHERS   = 1.

  IF sy-subrc <> 0.
    p_error = abap_true.
    RETURN.
  ENDIF.

  DELETE lt_data INDEX 1.

  LOOP AT lt_data INTO ls_data.
    SPLIT ls_data AT ',' INTO ls_route-route_id
                                ls_route-route_desc
                                ls_route-source_loc
                                ls_route-source_loc_desc
                                ls_route-dest_loc
                                ls_route-dest_loc_desc
                                ls_route-active.

    INSERT ztrn_route_hdr FROM VALUE #(
      client          = sy-mandt
      route_id        = ls_route-route_id
      route_desc      = ls_route-route_desc
      source_loc      = ls_route-source_loc
      source_loc_desc = ls_route-source_loc_desc
      dest_loc        = ls_route-dest_loc
      dest_loc_desc   = ls_route-dest_loc_desc
      active          = COND #( WHEN ls_route-active = 'X' THEN abap_true ELSE abap_false )
      created_by      = sy-uname
      created_at      = cl_abap_context_info=>get_system_time( )
      changed_by      = sy-uname
      changed_at      = cl_abap_context_info=>get_system_time( )
    ).

    IF sy-subrc = 0.
      ADD 1 TO p_count.
    ELSE.
      p_error = abap_true.
    ENDIF.
  ENDLOOP.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form upload_route_dist
*&---------------------------------------------------------------------*
FORM upload_route_dist USING p_file TYPE localfile
                        CHANGING p_error TYPE abap_bool
                                 p_count TYPE i.

  TYPES: BEGIN OF ty_route_dist,
           route_id     TYPE string,
           dist_km      TYPE string,
           transit_days TYPE string,
           route_type   TYPE string,
           toll_charges TYPE string,
         END OF ty_route_dist.

  DATA: lt_data TYPE TABLE OF string,
        ls_data TYPE string,
        ls_dist TYPE ty_route_dist.

  CLEAR: p_error, p_count.

  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename = p_file
      filetype = 'ASC'
    TABLES
      data_tab = lt_data
    EXCEPTIONS
      OTHERS   = 1.

  IF sy-subrc <> 0.
    p_error = abap_true.
    RETURN.
  ENDIF.

  DELETE lt_data INDEX 1.

  LOOP AT lt_data INTO ls_data.
    SPLIT ls_data AT ',' INTO ls_dist-route_id
                                ls_dist-dist_km
                                ls_dist-transit_days
                                ls_dist-route_type
                                ls_dist-toll_charges.

    INSERT ztrn_route_dist FROM VALUE #(
      client          = sy-mandt
      route_id        = ls_dist-route_id
      dist_km         = ls_dist-dist_km
      transit_days    = ls_dist-transit_days
      route_type      = ls_dist-route_type
      toll_charges    = ls_dist-toll_charges
      created_by      = sy-uname
      created_at      = cl_abap_context_info=>get_system_time( )
      changed_by      = sy-uname
      changed_at      = cl_abap_context_info=>get_system_time( )
    ).

    IF sy-subrc = 0.
      ADD 1 TO p_count.
    ELSE.
      p_error = abap_true.
    ENDIF.
  ENDLOOP.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form upload_transporter
*&---------------------------------------------------------------------*
FORM upload_transporter USING p_file TYPE localfile
                         CHANGING p_error TYPE abap_bool
                                  p_count TYPE i.

  TYPES: BEGIN OF ty_transporter,
           bp_no          TYPE string,
           gst_no         TYPE string,
           pan_no         TYPE string,
           fleet_size     TYPE string,
           rating         TYPE string,
           active         TYPE string,
           contact_person TYPE string,
           contact_phone  TYPE string,
           contact_email  TYPE string,
         END OF ty_transporter.

  DATA: lt_data TYPE TABLE OF string,
        ls_data TYPE string,
        ls_trans TYPE ty_transporter.

  CLEAR: p_error, p_count.

  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename = p_file
      filetype = 'ASC'
    TABLES
      data_tab = lt_data
    EXCEPTIONS
      OTHERS   = 1.

  IF sy-subrc <> 0.
    p_error = abap_true.
    RETURN.
  ENDIF.

  DELETE lt_data INDEX 1.

  LOOP AT lt_data INTO ls_data.
    SPLIT ls_data AT ',' INTO ls_trans-bp_no
                                ls_trans-gst_no
                                ls_trans-pan_no
                                ls_trans-fleet_size
                                ls_trans-rating
                                ls_trans-active
                                ls_trans-contact_person
                                ls_trans-contact_phone
                                ls_trans-contact_email.

    INSERT ztrn_transporter FROM VALUE #(
      client          = sy-mandt
      bp_no           = ls_trans-bp_no
      gst_no          = ls_trans-gst_no
      pan_no          = ls_trans-pan_no
      fleet_size      = ls_trans-fleet_size
      rating          = ls_trans-rating
      active          = COND #( WHEN ls_trans-active = 'X' THEN abap_true ELSE abap_false )
      contact_person  = ls_trans-contact_person
      contact_phone   = ls_trans-contact_phone
      contact_email   = ls_trans-contact_email
      created_by      = sy-uname
      created_at      = cl_abap_context_info=>get_system_time( )
      changed_by      = sy-uname
      changed_at      = cl_abap_context_info=>get_system_time( )
    ).

    IF sy-subrc = 0.
      ADD 1 TO p_count.
    ELSE.
      p_error = abap_true.
    ENDIF.
  ENDLOOP.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form upload_rate_hdr
*&---------------------------------------------------------------------*
FORM upload_rate_hdr USING p_file TYPE localfile
                     CHANGING p_error TYPE abap_bool
                              p_count TYPE i.

  TYPES: BEGIN OF ty_rate_hdr,
           rate_id    TYPE string,
           bp_no      TYPE string,
           valid_from TYPE string,
           valid_to   TYPE string,
           currency   TYPE string,
           status     TYPE string,
         END OF ty_rate_hdr.

  DATA: lt_data TYPE TABLE OF string,
        ls_data TYPE string,
        ls_rate TYPE ty_rate_hdr,
        lv_date_from TYPE dats,
        lv_date_to TYPE dats.

  CLEAR: p_error, p_count.

  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename = p_file
      filetype = 'ASC'
    TABLES
      data_tab = lt_data
    EXCEPTIONS
      OTHERS   = 1.

  IF sy-subrc <> 0.
    p_error = abap_true.
    RETURN.
  ENDIF.

  DELETE lt_data INDEX 1.

  LOOP AT lt_data INTO ls_data.
    SPLIT ls_data AT ',' INTO ls_rate-rate_id
                                ls_rate-bp_no
                                ls_rate-valid_from
                                ls_rate-valid_to
                                ls_rate-currency
                                ls_rate-status.

    " Convert date strings
    lv_date_from = ls_rate-valid_from.
    lv_date_to = ls_rate-valid_to.

    INSERT ztrn_rate_hdr FROM VALUE #(
      client          = sy-mandt
      rate_id         = ls_rate-rate_id
      bp_no           = ls_rate-bp_no
      valid_from      = lv_date_from
      valid_to        = lv_date_to
      currency        = ls_rate-currency
      status          = ls_rate-status
      created_by      = sy-uname
      created_at      = cl_abap_context_info=>get_system_time( )
      changed_by      = sy-uname
      changed_at      = cl_abap_context_info=>get_system_time( )
    ).

    IF sy-subrc = 0.
      ADD 1 TO p_count.
    ELSE.
      p_error = abap_true.
    ENDIF.
  ENDLOOP.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form upload_rate_itm
*&---------------------------------------------------------------------*
FORM upload_rate_itm USING p_file TYPE localfile
                     CHANGING p_error TYPE abap_bool
                              p_count TYPE i.

  TYPES: BEGIN OF ty_rate_itm,
           rate_id         TYPE string,
           item_no         TYPE string,
           route_id        TYPE string,
           truck_type      TYPE string,
           rate_per_km     TYPE string,
           loading_charges TYPE string,
           unloading_charges TYPE string,
           min_charge      TYPE string,
         END OF ty_rate_itm.

  DATA: lt_data TYPE TABLE OF string,
        ls_data TYPE string,
        ls_rate TYPE ty_rate_itm.

  CLEAR: p_error, p_count.

  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename = p_file
      filetype = 'ASC'
    TABLES
      data_tab = lt_data
    EXCEPTIONS
      OTHERS   = 1.

  IF sy-subrc <> 0.
    p_error = abap_true.
    RETURN.
  ENDIF.

  DELETE lt_data INDEX 1.

  LOOP AT lt_data INTO ls_data.
    SPLIT ls_data AT ',' INTO ls_rate-rate_id
                                ls_rate-item_no
                                ls_rate-route_id
                                ls_rate-truck_type
                                ls_rate-rate_per_km
                                ls_rate-loading_charges
                                ls_rate-unloading_charges
                                ls_rate-min_charge.

    INSERT ztrn_rate_itm FROM VALUE #(
      client          = sy-mandt
      rate_id         = ls_rate-rate_id
      item_no         = ls_rate-item_no
      route_id        = ls_rate-route_id
      truck_type      = ls_rate-truck_type
      rate_per_km     = ls_rate-rate_per_km
      loading_charges = ls_rate-loading_charges
      unloading_charges = ls_rate-unloading_charges
      min_charge      = ls_rate-min_charge
      created_by      = sy-uname
      created_at      = cl_abap_context_info=>get_system_time( )
      changed_by      = sy-uname
      changed_at      = cl_abap_context_info=>get_system_time( )
    ).

    IF sy-subrc = 0.
      ADD 1 TO p_count.
    ELSE.
      p_error = abap_true.
    ENDIF.
  ENDLOOP.

ENDFORM.

