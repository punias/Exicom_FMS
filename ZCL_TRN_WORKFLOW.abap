CLASS zcl_trn_workflow DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS: submit_for_approval
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
        iv_approver    TYPE uname OPTIONAL
      RETURNING
        VALUE(rv_task_id) TYPE sww_wiid
      RAISING
        cx_root.

    METHODS: approve_order
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
        iv_task_id     TYPE sww_wiid OPTIONAL
        iv_comments    TYPE string OPTIONAL
      RETURNING
        VALUE(rv_success) TYPE abap_bool
      RAISING
        cx_root.

    METHODS: reject_order
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
        iv_task_id     TYPE sww_wiid OPTIONAL
        iv_comments    TYPE string
      RETURNING
        VALUE(rv_success) TYPE abap_bool
      RAISING
        cx_root.

    METHODS: get_approver
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
      EXPORTING
        ev_approver     TYPE uname
        ev_approval_level TYPE i
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

    METHODS: send_approval_email
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
        iv_approver    TYPE uname
        iv_task_id     TYPE sww_wiid OPTIONAL
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS: determine_approver
      IMPORTING
        iv_total_cost TYPE ztrn_amount
      EXPORTING
        ev_approver   TYPE uname
        ev_level      TYPE i.

    METHODS: log_approval
      IMPORTING
        iv_frt_order_no TYPE ztrn_frt_order_no
        iv_approver    TYPE uname
        iv_status      TYPE ztrn_approval_status
        iv_comments    TYPE string OPTIONAL
        iv_task_id     TYPE sww_wiid OPTIONAL.

ENDCLASS.

CLASS zcl_trn_workflow IMPLEMENTATION.

  METHOD submit_for_approval.
    DATA: ls_order_hdr TYPE ztrn_order_hdr,
          lv_approver TYPE uname,
          lv_level TYPE i,
          lv_task_id TYPE sww_wiid.

    CLEAR rv_task_id.

    " Get order header
    SELECT SINGLE *
      FROM ztrn_order_hdr
      INTO ls_order_hdr
     WHERE frt_order_no = iv_frt_order_no.

    IF ls_order_hdr IS INITIAL.
      RETURN.
    ENDIF.

    " Determine approver based on amount
    IF iv_approver IS INITIAL.
      determine_approver(
        EXPORTING
          iv_total_cost = ls_order_hdr-total_cost
        IMPORTING
          ev_approver   = lv_approver
          ev_level      = lv_level
      ).
    ELSE.
      lv_approver = iv_approver.
    ENDIF.

    " Update order status
    UPDATE ztrn_order_hdr
       SET approval_status = 'P' " Pending
           changed_by      = sy-uname
           changed_at      = cl_abap_context_info=>get_system_time( )
     WHERE frt_order_no = iv_frt_order_no.

    " Log approval
    log_approval(
      iv_frt_order_no = iv_frt_order_no
      iv_approver    = lv_approver
      iv_status      = 'P'
      iv_task_id     = lv_task_id
    ).

    " Send email notification
    send_approval_email(
      iv_frt_order_no = iv_frt_order_no
      iv_approver    = lv_approver
      iv_task_id     = lv_task_id
    ).

    rv_task_id = lv_task_id.

  ENDMETHOD.

  METHOD approve_order.
    DATA: ls_order_hdr TYPE ztrn_order_hdr.

    CLEAR rv_success.

    " Get order header
    SELECT SINGLE *
      FROM ztrn_order_hdr
      INTO ls_order_hdr
     WHERE frt_order_no = iv_frt_order_no.

    IF ls_order_hdr IS INITIAL.
      RETURN.
    ENDIF.

    " Update order status
    UPDATE ztrn_order_hdr
       SET approval_status = 'A' " Approved
           status          = 'A' " Approved
           changed_by      = sy-uname
           changed_at      = cl_abap_context_info=>get_system_time( )
     WHERE frt_order_no = iv_frt_order_no.

    " Log approval
    log_approval(
      iv_frt_order_no = iv_frt_order_no
      iv_approver    = sy-uname
      iv_status      = 'A'
      iv_comments    = iv_comments
      iv_task_id     = iv_task_id
    ).

    rv_success = abap_true.

  ENDMETHOD.

  METHOD reject_order.
    DATA: ls_order_hdr TYPE ztrn_order_hdr.

    CLEAR rv_success.

    " Get order header
    SELECT SINGLE *
      FROM ztrn_order_hdr
      INTO ls_order_hdr
     WHERE frt_order_no = iv_frt_order_no.

    IF ls_order_hdr IS INITIAL.
      RETURN.
    ENDIF.

    " Update order status
    UPDATE ztrn_order_hdr
       SET approval_status = 'R' " Rejected
           status          = 'R' " Rejected
           changed_by      = sy-uname
           changed_at      = cl_abap_context_info=>get_system_time( )
     WHERE frt_order_no = iv_frt_order_no.

    " Log rejection
    log_approval(
      iv_frt_order_no = iv_frt_order_no
      iv_approver    = sy-uname
      iv_status      = 'R'
      iv_comments    = iv_comments
      iv_task_id     = iv_task_id
    ).

    rv_success = abap_true.

  ENDMETHOD.

  METHOD get_approver.
    DATA: ls_order_hdr TYPE ztrn_order_hdr.

    CLEAR: ev_approver, ev_approval_level, rv_success.

    " Get order header
    SELECT SINGLE *
      FROM ztrn_order_hdr
      INTO ls_order_hdr
     WHERE frt_order_no = iv_frt_order_no.

    IF ls_order_hdr IS INITIAL.
      RETURN.
    ENDIF.

    " Determine approver
    determine_approver(
      EXPORTING
        iv_total_cost = ls_order_hdr-total_cost
      IMPORTING
        ev_approver   = ev_approver
        ev_level      = ev_approval_level
    ).

    rv_success = abap_true.

  ENDMETHOD.

  METHOD send_approval_email.
    DATA: lo_send_request TYPE REF TO cl_bcs,
          lo_document     TYPE REF TO cl_document_bcs,
          lo_recipient    TYPE REF TO cl_cam_address_bcs,
          lv_subject     TYPE so_obj_des,
          lv_body        TYPE string,
          ls_order_hdr   TYPE ztrn_order_hdr.

    CLEAR rv_success.

    " Get order details
    SELECT SINGLE *
      FROM ztrn_order_hdr
      INTO ls_order_hdr
     WHERE frt_order_no = iv_frt_order_no.

    IF ls_order_hdr IS INITIAL.
      RETURN.
    ENDIF.

    " Prepare email
    lv_subject = |Freight Order Approval Required - { iv_frt_order_no }|.
    lv_body = |Freight Order { iv_frt_order_no } requires your approval.\n\n| &&
              |Order Date: { ls_order_hdr-order_date }\n| &&
              |Total Cost: { ls_order_hdr-total_cost } { ls_order_hdr-currency }\n| &&
              |Please review and approve/reject the order.|.

    TRY.
        " Create email document
        lo_document = cl_document_bcs=>create_document(
          i_type    = 'RAW'
          i_subject = lv_subject
          i_text    = lv_body
        ).

        " Create send request
        lo_send_request = cl_bcs=>create_persistent( ).

        " Add document
        lo_send_request->set_document( lo_document ).

        " Add recipient
        lo_recipient = cl_cam_address_bcs=>create_internet_address( iv_approver ).
        lo_send_request->add_recipient( lo_recipient ).

        " Send email
        lo_send_request->send( ).
        COMMIT WORK.

        rv_success = abap_true.

      CATCH cx_root.
        " Error handling
        rv_success = abap_false.
    ENDTRY.

  ENDMETHOD.

  METHOD determine_approver.
    CLEAR: ev_approver, ev_level.

    " Approval matrix based on cost
    IF iv_total_cost < 50000.
      " Auto-approved
      ev_approver = sy-uname.
      ev_level = 0.
    ELSEIF iv_total_cost >= 50000 AND iv_total_cost < 200000.
      " Logistics Manager
      ev_approver = 'LOGISTICS_MGR'. " To be configured
      ev_level = 1.
    ELSE.
      " Plant Head
      ev_approver = 'PLANT_HEAD'. " To be configured
      ev_level = 2.
    ENDIF.

  ENDMETHOD.

  METHOD log_approval.
    DATA: ls_log TYPE ztrn_approval_log,
          lv_entry_no TYPE ztrn_log_entry_no.

    " Get next log entry number
    SELECT MAX( log_entry_no )
      FROM ztrn_approval_log
      INTO lv_entry_no
     WHERE frt_order_no = iv_frt_order_no.

    IF lv_entry_no IS INITIAL.
      lv_entry_no = 1.
    ELSE.
      ADD 1 TO lv_entry_no.
    ENDIF.

    " Create log entry
    ls_log-frt_order_no = iv_frt_order_no.
    ls_log-log_entry_no = lv_entry_no.
    ls_log-approver = iv_approver.
    ls_log-approval_status = iv_status.
    ls_log-comments = iv_comments.
    ls_log-timestamp = cl_abap_context_info=>get_system_time( ).
    ls_log-workflow_task_id = iv_task_id.

    INSERT ztrn_approval_log FROM ls_log.

  ENDMETHOD.

ENDCLASS.

