
REPORT ZTRN_TRUCK_SELECTION.

PARAMETERS: p_route TYPE char10,
            p_truck TYPE char10.

DATA: gt_data TYPE STANDARD TABLE OF ztrn_rate,
      gv_cheapest TYPE p.

* Fetch rates
SELECT * FROM ztrn_rate
  INTO TABLE gt_data
 WHERE route_id = p_route
   AND truck_type = p_truck.

* Logic to calculate cheapest rate goes here
