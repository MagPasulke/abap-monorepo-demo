INTERFACE zif_mono_demo_clock PUBLIC.
  METHODS today
    RETURNING
      VALUE(result) TYPE d.
  METHODS now
    RETURNING
      VALUE(result) TYPE timestampl.
ENDINTERFACE.
