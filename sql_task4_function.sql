
CREATE TABLE regions (
    region_id SERIAL PRIMARY KEY,
    region_name VARCHAR(100) NOT NULL UNIQUE,
    tax_rate NUMERIC(4, 3) NOT NULL 
);


INSERT INTO regions (region_name, tax_rate) VALUES
('North', 0.050), -- 5.0%
('South', 0.045), -- 4.5%
('East', 0.060),  -- 6.0%
('West', 0.055);  -- 5.5%


SELECT * FROM regions;


functions

example :1


cREATE OR REPLACE FUNCTION get_tax_rate(
    p_region_name VARCHAR
) 
RETURNS NUMERIC(4, 3) 
LANGUAGE plpgsql
AS $$
DECLARE
    v_tax_rate NUMERIC(4, 3);
BEGIN
    SELECT tax_rate INTO v_tax_rate
    FROM regions
    WHERE region_name ILIKE p_region_name;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Region "%" not found in the regions table.', p_region_name;
    END IF;

    RETURN v_tax_rate;
END;
$$;

SELECT get_tax_rate('North');





example :2


CREATE OR REPLACE FUNCTION calculate_total_price(
    p_base_price NUMERIC,
    p_region_name VARCHAR
) 
RETURNS NUMERIC 
LANGUAGE plpgsql
AS $$
DECLARE
    v_tax_rate NUMERIC(4, 3);
    v_tax_amount NUMERIC;
    v_total_price NUMERIC;
BEGIN
    v_tax_rate := get_tax_rate(p_region_name);

    v_tax_amount := p_base_price * v_tax_rate;

    v_total_price := p_base_price + v_tax_amount;

    RETURN ROUND(v_total_price, 2); 
END;
$$;

SELECT 
    calculate_total_price(100.00, 'East') AS final_price,
    100.00 * get_tax_rate('East') AS calculated_tax;

SELECT 
    calculate_total_price(45.00, 'West') AS final_price;
