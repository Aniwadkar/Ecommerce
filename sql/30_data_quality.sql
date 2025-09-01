DO $$
DECLARE v_null_prod int; v_null_geo int; v_null_ful int;
BEGIN
  SELECT
    SUM((product_key    IS NULL)::int),
    SUM((geo_key        IS NULL)::int),
    SUM((fulfilment_key IS NULL)::int)
  INTO v_null_prod, v_null_geo, v_null_ful
  FROM dwh.fact_sales;

  IF v_null_prod > 0 THEN
    RAISE WARNING 'DQ: product_key null rows = %', v_null_prod;
  END IF;
  IF v_null_geo > 0 THEN
    RAISE WARNING 'DQ: geo_key null rows = %', v_null_geo;
  END IF;
  IF v_null_ful > 0 THEN
    RAISE WARNING 'DQ: fulfilment_key null rows = %', v_null_ful;
  END IF;
END $$;