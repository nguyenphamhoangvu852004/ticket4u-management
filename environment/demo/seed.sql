-- Applied only to the isolated demo MySQL volume during initialization.
-- Keep one active ticket with a stock of 1,000 for the booking walkthrough.
DELETE FROM ticket4u.ticket_order_details_202502;
DELETE FROM ticket4u.ticket_order_202502;
DELETE FROM ticket4u.ticket_order_202612;
DELETE FROM ticket4u.ticket_item WHERE id <> 4;
DELETE FROM ticket4u.ticket WHERE id <> 2;
UPDATE ticket4u.ticket
SET name = 'Ticket4U Demo', start_time = NOW() - INTERVAL 1 DAY,
    end_time = NOW() + INTERVAL 1 YEAR, status = 1
WHERE id = 2;
UPDATE ticket4u.ticket_item
SET name = 'Demo ticket', stock_initial = 1000, stock_available = 1000,
    is_stock_prepared = 0, sale_start_time = NOW() - INTERVAL 1 DAY,
    sale_end_time = NOW() + INTERVAL 1 YEAR, status = 1
WHERE id = 4;
