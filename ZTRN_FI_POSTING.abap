
REPORT ZTRN_FI_POSTING.

PARAMETERS: p_order TYPE ztrn_frt_order_no,
            p_type  TYPE char1 DEFAULT 'A' " A=Accrual, C=Actual Cost
            .

DATA: lo_fi_posting TYPE REF TO zcl_trn_fi_posting,
      ls_document   TYPE zcl_trn_fi_posting=>ty_fi_document.

START-OF-SELECTION.

  CREATE OBJECT lo_fi_posting.

  CASE p_type.
    WHEN 'A'. " Accrual
      lo_fi_posting->post_freight_accrual(
        EXPORTING
          iv_frt_order_no = p_order
        IMPORTING
          es_document     = ls_document
      ).

      IF ls_document-doc_no IS NOT INITIAL.
        WRITE: / 'Accrual Document Posted Successfully',
               / 'Document Number:', ls_document-doc_no,
               / 'Fiscal Year:', ls_document-fisc_year,
               / 'Posting Date:', ls_document-posting_date.
      ELSE.
        WRITE: / 'Error posting accrual document'.
      ENDIF.

    WHEN 'C'. " Actual Cost
      lo_fi_posting->post_actual_cost(
        EXPORTING
          iv_frt_order_no = p_order
        IMPORTING
          es_document     = ls_document
      ).

      IF ls_document-doc_no IS NOT INITIAL.
        WRITE: / 'Actual Cost Document Posted Successfully',
               / 'Document Number:', ls_document-doc_no,
               / 'Fiscal Year:', ls_document-fisc_year,
               / 'Posting Date:', ls_document-posting_date.
      ELSE.
        WRITE: / 'Error posting actual cost document'.
      ENDIF.

    WHEN OTHERS.
      WRITE: / 'Invalid posting type. Use A for Accrual or C for Actual Cost'.
  ENDCASE.
