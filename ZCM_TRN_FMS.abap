CLASS zcm_trn_fms DEFINITION
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_abap_behv_message.
    INTERFACES if_t100_message.

    CONSTANTS:
      BEGIN OF route_not_found,
        msgid TYPE symsgid VALUE 'ZTRN_FMS',
        msgno TYPE symsgno VALUE '001',
        attr1 TYPE scx_attrname VALUE 'ROUTE_ID',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF route_not_found,

      BEGIN OF invalid_amount,
        msgid TYPE symsgid VALUE 'ZTRN_FMS',
        msgno TYPE symsgno VALUE '002',
        attr1 TYPE scx_attrname VALUE 'AMOUNT',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF invalid_amount.

    DATA route_id TYPE ztrn_route_id READ-ONLY.
    DATA amount TYPE ztrn_amount READ-ONLY.

    METHODS constructor
      IMPORTING
        severity TYPE if_abap_behv_message=>t_severity DEFAULT if_abap_behv_message=>severity-error
        textid   LIKE if_t100_message=>t100key OPTIONAL
        previous LIKE previous OPTIONAL
        route_id TYPE ztrn_route_id OPTIONAL
        amount   TYPE ztrn_amount OPTIONAL.

  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.

CLASS zcm_trn_fms IMPLEMENTATION.

  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( previous = previous ).
    me->if_abap_behv_message~m_severity = severity.
    me->if_t100_message~t100key = textid.
    me->route_id = route_id.
    me->amount = amount.
  ENDMETHOD.

ENDCLASS.

